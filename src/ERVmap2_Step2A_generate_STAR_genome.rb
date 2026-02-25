################
# ERVmap2.rb   #
#    Step 2A   #
# Toshi Shioda #
################

###################################################################################################
# Step 2A (ERVmap2_Stap2A_generate_STAR_genome.rb): Generate a STAR genome                        #
# Dependency: STAR                                                                                #
# Input: Genome fasta file, Genome GTF file, input fastq read length, STAR_genome_build_multicore #
# Output: STAR genome directory STARgenome in the working directory                               #
###################################################################################################

=begin

[Global parameter hash $parameter keys]
working_directory
genome_fasta_file
genome_gtf_file
input_fastq_read_length
STAR
STAR_genome_build_multicore

[STAR genome generation command]
STAR --runMode genomeGenerate \
--runThreadN <STAR_genome_build_multicore>  \
--genomeDir <working_directory>/STARgenome_<input_fastq_read_length>nt \
--genomeFastaFiles <genome_fasta_file> \
--sjdbGTFfile <genome_gtf_file> \
--sjdbOverhang <input_fastq_read_length - 1>

=end

puts "\n####################################"
puts "# Step 2A: Generate a STAR genome. #"
puts "####################################\n"

begin
  if File.exist?($parameters["genome_fasta_file"])
    puts "Genome fasta file found: #{$parameters["genome_fasta_file"]}"
  else
    puts "Genome fasta file was not found."
    puts "ERVmap2 was aborted at Stage 2A: STAR genome generation."
    exit
  end
rescue
  puts "Genome fasta file was not correctly specified."
  puts "ERVmap2 was aborted at Stage 2A: STAR genome generation."
  exit
end

begin
  if File.exist?($parameters["genome_gtf_file"])
    puts "Genome gtf file found: #{$parameters["genome_gtf_file"]}"
  else
    puts "Genome gtf file was not found."
    puts "ERVmap2 was aborted at Stage 2A: STAR genome generation."
    exit
  end
rescue
  puts "Genome gtf file was not correctly specified."
  puts "ERVmap2 was aborted at Stage 2A: STAR genome generation."
  exit
end

puts "Input fastq read length (single read): #{$parameters["input_fastq_read_length"]}"

sjdOverhangValue = $parameters["input_fastq_read_length"].to_i - 1
puts "Creating a STAR genome: #{$parameters["working_directory"]}/STARgenome"

# Constructing STAR command
starGGcommand = "#{$parameters["STAR"]} --runMode genomeGenerate "

# Multicore run option
starGGcommand += "--runThreadN #{$parameters["STAR_genome_build_multicore"]} "

# Specifying the location of the output genome directory
$parameters["STAR_genome_directory"] = "#{$parameters["working_directory"]}/STARgenome"
starGGcommand += "--genomeDir #{$parameters["STAR_genome_directory"]} "

# Specifying the location of the genome fasta file.
starGGcommand += "--genomeFastaFiles #{$parameters["genome_fasta_file"]} "

# Specifying the location of the genome gtf file.
starGGcommand += "--sjdbGTFfile #{$parameters["genome_gtf_file"]} "

# Specifying the sjdb overhand value.
starGGcommand += "--sjdbOverhang #{sjdOverhangValue} "

# Specifying the location of log files.
starGGcommand += "--outFileNamePrefix #{$parameters["working_directory"]}"

# Executing the STAR genome generation command.
`#{starGGcommand}`

# Completing Step 2A: STAR genome generation.
puts "\n\n >>> ERVmap2 Step 2A: STAR genome generation completed. <<<\n\n"
