################
# ERVmap2.rb   #
#    Step 2    #
# Toshi Shioda #
################

########################################################################################################
# Step 2: Align paired-end trimmed fastq reads to a genome reference sequence using the STAR aligner   #
# Dependency: STAR                                                                                     #
# Input: Paired-end trimmed fastq files *.R1_val_1.fq and *.R2_val_2.fq in the trimmed_fastq directory #
# Input: A STAR Genome folder for a reference genome                                                   #
# Output: STAR output Aligned.out.bam files in raw_bam directory and log files in STARout directory.   #
########################################################################################################


=begin

This script expects trimGalore-processed *.R1_val_1.fq.gz and *.R2_val_2.fq.gz paired-end fastq files (.gz)
in TGOUTDIR = "#{$parameters["working_directory"]}/trimmed_fastq".

[Global parameter hash $parameter keys]
# Data file directories and configuration values
working_directory
input_fastq_directory
input_fastq_read_length
STAR_genome_directory
genome_fasta_file
genome_gtf_file

# Computational tool directories and multicore numbers
STAR
STAR_genome_build_multicore
STAR_run_multicore

[STAR genome generation command]
STAR --runMode genomeGenerate \
--runThreadN <STAR_genome_build_multicore>  \
--genomeDir <working_directory>/STARgenome_<input_fastq_read_length - 1>nt \
--genomeFastaFiles <genome_fasta_file> \
--sjdbGTFfile <genome_gtf_file> \
--sjdbOverhang <input_fastq_read_length - 1>

[STAR command]
STAR --runThreadN <STAR_run_multicore>  \
--genomeDir <working_directory>/STARgenome_<input_fastq_read_length - 1>nt \
--alignIntronMax 1 --alignEndsType EndToEnd \
--readFilesCommand gunzip -c \
--outSAMtype BAM Unsorted \
--outFileNamePrefix STARout \
--readFilesIn <*.R1_val_1.fq.gz> <*.R2_val_2.fq.gz>


Note: --alignIntronMax 1 --alignEndsType EndToEnd 
These options exclude cellular mRNA species spanning more than a single exon.

=end

require 'fileutils' # File handling utility necessary to move files.

# TrimGalore output directory for trimmed fastq files. This is defined in Step 1.
TGOUTDIR = "#{$parameters["working_directory"]}/trimmed_fastq" unless defined?(TGOUTDIR)

STAROUTDIR = "#{$parameters["working_directory"]}/STARout" # STAR output directory.
RAWBAMDIR = "#{$parameters["working_directory"]}/raw_bam" # Directory for raw BAM files.

# Function
def get_sample_name(r1_fastq)
  r1_fastq =~ /#{TGOUTDIR}\/(.+)\.R1_val_1\.fq.gz/
  return $1
end


puts "\n############################################"
puts "# Step 2: Align reads to reference genome. #"
puts "############################################\n"

#######################################
# Generate a STAR genome if necessary #
#######################################

begin
  if Dir.exist?($parameters["STAR_genome_directory"])
    puts "Aligning reads to the STAR genome: #{$parameters["STAR_genome_directory"]}"
  else
    puts "STAR genome is not specified. Creating a new STAR genome."
    require "./ERVmap2_Step2A_generate_STAR_genome"
  end
rescue
  puts "STAR genome is not correctly specified. Creating a new STAR genome."
  require "./ERVmap2_Step2A_generate_STAR_genome"
end


##############################################################################
# ChIP-seq like alignment of ERV viral RNA to the referene genome using STAR #
##############################################################################

# Finding *.R1_val_1.fq files
r1_fastqs = Dir.glob("#{TGOUTDIR}/*.R1_val_1.fq.gz")
puts "R1 fastq.gz files found: Number = #{r1_fastqs.length}"

# Creating STAR output directory
Dir.mkdir(STAROUTDIR) unless Dir.exist?(STAROUTDIR)

# Constructing STAR command
starCommandTemplate = "#{$parameters["STAR"]} "

# Multicore run option
starCommandTemplate += "--runThreadN #{$parameters["STAR_run_multicore"]} "

# Adding STAR genome
starCommandTemplate += "--genomeDir #{$parameters["STAR_genome_directory"]} "

# Adding ChIP-seq like options to exclude mRNA species spanning more than a single exon
starCommandTemplate += "--alignIntronMax 1 --alignEndsType EndToEnd "

# Specifying compressed fastq read tool
starCommandTemplate += "--readFilesCommand gunzip -c "

# Specifying output type
starCommandTemplate += "--outSAMtype BAM Unsorted "

# Loop
r1_fastqs.each do |r1_fastq|
  sample_name = get_sample_name(r1_fastq)
  r2_fastq = r1_fastq.sub 'R1_val_1', 'R2_val_2'
  # puts "Aligning paired end reads: #{r1_fastq} #{r2_fastq}"
  starCommand = starCommandTemplate + "--readFilesIn #{r1_fastq} #{r2_fastq} "
  starCommand += "--outFileNamePrefix #{STAROUTDIR}/#{sample_name}"
  puts "Mapping #{sample_name}"
  # puts starCommand
  `#{starCommand}`
end

# Creating an output directory for raw BAM files
Dir.mkdir(RAWBAMDIR) unless Dir.exist?(RAWBAMDIR)

# Moving files
puts "Moving raw BAM files to #{RAWBAMDIR} directory."
FileUtils.mv(Dir.glob("#{STAROUTDIR}/*Aligned.out.bam"), "#{RAWBAMDIR}")


# Completing Step 2: Aligning.
puts "\n\n >>> ERVmap2 Step 2: Aligning completed. <<<\n\n"
