################
# ERVmap2.rb   #
#    Step 1    #
# Toshi Shioda #
################

##############################################################################################################
# Step 1: Trimming adaptors and low quality regions using trimGalore.                                        #
# Specify the directory containign the input paired-end Illumina sequencing fastq files                      #
# *.R1.fastq.gz and *.R2.fastq.gz in the ERVmap2.yaml file under input_fastq_directory.                      #
# Dependencies: trimGalore and fastQC                                                                        #
# Input files: Paired-end fastqs /*.R1.fastq.gz and /*.R2.fastq.gz                                           #
# Output: Trimmed and QC-filtered.fq.gz files in trimmed_fastq directory created in the working directory.   #
##############################################################################################################

=begin

[Global parameter hash $parameter keys]
# Data file directories
working_directory
input_fastq_directory

# Computational tool directories and multicore numbers
trim_galore
trim_galore_multicore
fastQC
fastQC_multicore

=end

require 'fileutils' # File handling utility necessary to move files.

TGOUTDIR = "#{$parameters["working_directory"]}/trimmed_fastq" # TrimGalore output directory for trimmed fastq files.
TGLOGFILE = "#{$parameters["working_directory"]}/trim_galore.log" # TrimGalore log file.
FQOUTDIR = "#{$parameters["working_directory"]}/trimmed_fastQC" # Directory for TrimGalore report filea and fastQC output files.


puts "\n########################################################################"
puts "# Step 1: Trimming adaptors and low quality regions using trimGalore.  #"
puts "########################################################################\n"

# Finding *.R1.fastq.gz files
r1_fastqs = Dir.glob("#{$parameters["input_fastq_directory"]}/*.R1.fastq.gz")
puts "R1 fastqs found: Number = #{r1_fastqs.length}"

# Creating an output directory for trimmed fastq files in the working directory
Dir.mkdir(TGOUTDIR) unless Dir.exist?(TGOUTDIR)

# Creating a log file for TrimGalore in the working directory.
File.open(TGLOGFILE, "w") do |f|
  f.puts "TrimGalore Log #{Time.now}"
end
# TrimGalore options
# fastQC is not included in the TrimGalore option.
# fastQC will be performed separately later with a multicore option.
tgoptions = "--length 40 --quality 25 --illumina --paired --output_dir #{TGOUTDIR}"

# Loop for TrimGalore
r1_fastqs.each do |r1_fastq|
  r2_fastq = r1_fastq.sub 'R1', 'R2'
  puts "Processing paired end reads: #{r1_fastq} #{r2_fastq}"
  tgcommand = "#{$parameters["trim_galore"]} --core #{$parameters["trim_galore_multicore"]} #{tgoptions} #{r1_fastq} #{r2_fastq}"
  `#{tgcommand} 2>&1 | tee -a #{TGLOGFILE}` # Copying the console to the TrimGalore.log file.
end

# Finding *.fq.gz trimmed-gzipped fastq files
trimmed_fastqgz_array = Dir.glob("#{TGOUTDIR}/*.fq.gz")
trimmed_fastqgz_string = trimmed_fastqgz_array.join(" ")

# Running fastQC for multiple *.fq.gz trimmed fastq files with multicore
fastQCcommand = "#{$parameters["fastQC"]} --threads #{$parameters["fastQC_multicore"]} #{trimmed_fastqgz_string}"
`#{fastQCcommand}`

# Moving fastQC outputs to trimmed_fastQC directory
# Creating the output directory
Dir.mkdir(FQOUTDIR}) unless Dir.exist?(FQOUTDIR})
puts "Moving trim_galore and fastQC report files to #{FQOUTDIR} directory."
FileUtils.mv(Dir.glob("#{TGOUTDIR}/*.html"), "#{FQOUTDIR}")
FileUtils.mv(Dir.glob("#{TGOUTDIR}/*.zip"), "#{FQOUTDIR}")
FileUtils.mv(Dir.glob("#{TGOUTDIR}*.txt"), "#{FQOUTDIR}")

# Completing Step 1: Trimming.
puts "\n\n >>> ERVmap2 Step 1: Trimming completed. <<<\n\n"

=begin
[Btrim command line in the original ERVmap]

btrim_mac -l 40 -w 10 -a 25 -p illumina_adapter.txt -3 -P -o btrim_g_se.out

[trimGalore (TG) options]
miminum insert size = 40 bp (-l 40)
>> TG option: --length 40

size of moving window for quality trimming = 10 bp (-w 10)
cutoff for average quality scores within the moving window for trimming = 25 (-a 25)
>> TG option: --quality 25

remove Illumina adaptor (-p illumina_adapter.txt)
3'-adaptor trimming only (-3)
pass if no adaptor is found (-P)
>> TG option: --illumina

>> TG option for ensuring paired-end trimming: --paired
>> TG option to run fastqc: --fastqc
>> TG option not to zip the output file: --dont_gzip

output filename = btrim_g_se.out (-o btrim_g_se.out)
>> TG option to specify the output directory: --output_dir trimmed_fastqs

=end