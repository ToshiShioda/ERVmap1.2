################
# ERVmap2.rb   #
#    Step 0    #
# Toshi Shioda #
################

############################################################
# Step 0: Initialize the system using ERVmap2.yaml file.   #
# Check the required files.                                #
# Check the dependncies.                                   #
# Load directories or file locations to global parameters. #
############################################################

=begin

[Dependencies]
bedtools
deeptools
edgeR (R/Bioconductor package)
STAR (aligner)
sambamba
trimGalore

[Example of ERVmap2 configuration (ERVmap2.yaml)]

## ERVmap2 configuration (ERVmap2.yaml) ##

# Specify working directory where result files/directories will be stored.
working_directory: /Volumes/ORANGE/ERVmap2_data

# Specify directory containing input fastq files.
input_fastq_directory: /Volumes/ORANGE/ERVmap2_data/fastq

# If a STAR genome is available, specify its directory.
# Note that the option --sjdbOverhang should be <length of fastq single read> - 1.
STAR_genome_directory: /Volumes/ORANGE/ERVmap2_data/STARgenome

# If you need to build a new STAR genome, specify the necessary files here.
genome_fasta_file: /Users/toshishioda/genomeReferences/hg38/STARgenome_hg38_input_reference_files/Homo_sapiens.GRCh38.dna.primary_assembly.fa
genome_gtf_file: /Users/toshishioda/genomeReferences/hg38/STARgenome_hg38_input_reference_files/Homo_sapiens.GRCh38.81.selected.gtf
input_fastq_read_length: 75

# Specify bed file listing ERVs with coordinates and IDs.
ERV_list: /Users/toshishioda/GitHub/ERVmap2/dat/HERVlists/ERVmap2_hg38_HERVlist.bed

# List sizes of chromosomes in the genome.
chromosome_sizes: /Users/toshishioda/GitHub/ERVmap2/dat/ChromosomeSizes/Human_hg38_chromosome_sizes.txt

# Specify locations of dependencies.
trim_galore: /Users/toshishioda/miniforge3/envs/ERVmap2/bin/trim_galore
fastQC: /Users/toshishioda/miniforge3/envs/ERVmap2/bin/fastqc
R: /Users/toshishioda/miniforge3/envs/ERVmap2/bin/R
STAR: /opt/homebrew/bin/star
sambamba: /opt/homebrew/bin/sambamba
bedtools: /Users/toshishioda/miniforge3/envs/ERVmap2/bin/bedtools
deeptools: /Users/toshishioda/miniforge3/envs/deeptools/bin/deeptools

# Configure multicore (thread) numbers of dependencies.
trim_galore_multicore: 32 # Specify TrimGalore mulicore size (suggested=32)
fastQC_multicore: 16 # Specify fastQC mulicore size (suggested=8)
STAR_genome_build_multicore: 16 # Specify STAR genome build mulicore size (suggested=16)
STAR_run_multicore: 20 # Specify STAR run mulicore size (suggested=20)
sambamba_memory: 32 # Specify sambamba memory size in gigabytes (suggested=32)
sambamba_multicore: 16 # Specify sambamba multicore size (suggested=16)
sambamba_hash_table_size: 4000000 # Specify sambamba hash table size for markdup (suggested=4000000)
sambamba_overflow_list_size: 600000 # Specify sambamba overflow list size for markdup (suggested=600000)

=end

puts "\n#################################"
puts "# Step 0: Initializing ERVmap2. #"
puts "#################################\n"

require "yaml"

# Load ERVmap2.yaml configuration file to $parameters global hash.
$parameters = YAML.load_file("../dat/ERVmap2.yaml")

=begin
# Display loaded parameters.
$parameters.each do |key, value|
  puts "#{key}: #{value}"
end
=end

############################
# Check loaded parameters. #
############################

begin
  if Dir.exist?($parameters["working_directory"])
    puts "Working directory: #{$parameters["working_directory"]}"
  else
    puts "Working directory was not found."
    puts "ERVmap2 was aborted at Stage 0: Initialization."
    exit
  end
rescue
  puts "Working directory is not correctly specified."
  puts "ERVmap2 was aborted at Stage 0: Initialization."
  exit
end 

begin
  if Dir.exist?($parameters["input_fastq_directory"])
    puts "Input fastq directory: #{$parameters["input_fastq_directory"]}"
  else
    puts "Input fastq directory was not found."
    puts "ERVmap2 was aborted at Stage 0: Initialization."
    exit
  end
rescue
  puts "Input fastq directory is not correctly specified"
  puts "ERVmap2 was aborted at Stage 0: Initialization."
  exit
end 

puts "Input fastq read length (single read): #{$parameters["input_fastq_read_length"]}"

begin
  if File.exist?($parameters["ERV_list"])
    puts "ERV list .bed file: #{$parameters["ERV_list"]}"
  else
    puts "ERV list .bed file was not found."
    puts "ERVmap2 was aborted at Stage 0: Initialization."
    exit
  end
rescue
  puts "ERV list .bed file is not correctly specified"
  puts "ERVmap2 was aborted at Stage 0: Initialization."
  exit
end 

begin
  if File.exist?($parameters["chromosome_sizes"])
    puts "Chromosome size .txt file: #{$parameters["chromosome_sizes"]}"
  else
    puts "Chromosome size .txt file was not found."
    puts "ERVmap2 was aborted at Stage 0: Initialization."
    exit
  end
rescue
  puts "Chromosome size .txt file is not correctly specified"
  puts "ERVmap2 was aborted at Stage 0: Initialization."
  exit
end 

begin
  if Dir.exist?($parameters["STAR_genome_directory"])
    puts "STAR genome directory: #{$parameters["STAR_genome_directory"]}"
  else
    puts "STAR genome directory was not found."
  end
rescue
  puts "STAR genome directory is not correctly specified."
end 

begin
  if File.exist?($parameters["genome_fasta_file"])
    puts "Genome fasta file: #{$parameters["genome_fasta_file"]}"
  else
    puts "Genome fasta file was not found."
  end
rescue
  puts "Genome fasta file is not correctly specified."
end 

begin
  if File.exist?($parameters["genome_gtf_file"])
    puts "Genome gtf file: #{$parameters["genome_gtf_file"]}"
  else
    puts "Genome gtf file was not found."
  end
rescue
  puts "Genome fasta gtf is not correctly specified."
end 

puts "\n* Checking sambamba: #{$parameters["sambamba"]}"; puts %x(#{$parameters["sambamba"]} --version 2>&1 | head -n 4 | tail -n +2)
puts "sambamba memory size = #{$parameters["sambamba_memory"]}GB"
puts "sambamba multicore = #{$parameters["sambamba_multicore"]}"
puts "sambamba hash table size = #{$parameters["sambamba_hash_table_size"]}"
puts "sambamba overflow list size = #{$parameters["sambamba_overflow_list_size"]}"

puts "\n* Checking bedtools: #{$parameters["bedtools"]}"; puts %x(#{$parameters["bedtools"]} --version)
puts "\n* Checking deeptools: #{$parameters["deeptools"]}"; puts %x(#{$parameters["deeptools"]} --version)
puts "\n* Checking FastQC"; puts %x(#{$parameters["fastQC"]} -version)
puts "\n* Checking R"; puts %x(#{$parameters["R"]} --version | head -n 3)

puts "\n* Checking STAR aligner with #{$parameters["STAR"]}"
puts %x(#{$parameters["STAR"]} --version)
puts "STAR genome build multicore = #{$parameters["STAR_genome_build_multicore"]}"
puts "STAR alignment run multicore = #{$parameters["STAR_run_multicore"]}"

puts "\n* Checking Trim Galore with #{$parameters["trim_galore"]} cores: #{$parameters["trim_galore_multicore"]}"
puts %x(#{$parameters["trim_galore"]} --core #{$parameters["trim_galore_multicore"]} -version)
puts %x(#{$parameters["trim_galore"]} --core #{$parameters["trim_galore_multicore"]})

puts "\n* Checking fastQC with #{$parameters["fastQC"]} cores: #{$parameters["fastQC_multicore"]}"
puts %x(#{$parameters["fastQC"]} --threads #{$parameters["fastQC_multicore"]} --version)

puts "\n* Sex is specified: #{$parameters["sex"]}"
puts "\n* Reference genome is specified: #{$parameters["reference_genome"]}"


# Completing Step 0: Initialization.
puts "\n\n >>> ERVmap2 Step 0: Initialization completed. <<<\n\n"
