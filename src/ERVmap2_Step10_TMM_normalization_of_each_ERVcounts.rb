##################
# ERVmap_ruby.rb #
#    Step 10    #
# Toshi Shioda   #
##################

#############################################################################################################
# Step 10: Normalizing raw ERV counts using the TMM effective library size                                  #
# Input: Raw ERV count files <sample_name>.ERVcnt.txt in ERVcounts directory                                #
# Input: Library_sizes.txt (generated in STAGE9 by ERVmap_ruby_STAGE9_TMMnormalization_ERVcounts.R)         #
# Output: Effective_library_sizes.txt                                                                       #
# Output: <sample_name>.norm.ERVcounts.txt normalized ERV count files in TMM_normalized_ERVcounts directory #
#############################################################################################################

=begin

This script expects raw ERV count file raw_ERV_counts.txt in the working directory.
RAWERVCOUNTS = "#{$parameters["working_directory"]}/raw_ERV_counts.txt"

# Data file directories and configuration values
None

# Computational tool directories and configurations
None

=end

# Raw ERV count files <sample_name>.ERVcnt.txt are stored in ERVcounts directory. This is defined in Step 7.
ERVCOUNTDIR = "#{$parameters["working_directory"]}/ERVcounts" unless defined?(ERVCOUNTDIR)

# TMM-normalized library size file. This is defined in Step 9.
LIBSIZE = "#{$parameters["working_directory"]}/Library_sizes.txt" unless defined?(LIBSIZE)

EFFECTLIBSIZE = "#{$parameters["working_directory"]}/Effective_library_sizes.txt"
NORMERVCOUNTDIR = "#{$parameters["working_directory"]}/normERVcounts"

# Prepare a hash: key = sample_name, value = effective_library_size
effective_lib_size_hash = {}

# Functions

def get_sample_name(cntfile)
  cntfile =~ /^#{ERVCOUNTDIR}\/(.+)\.ERVcnt.txt$/
  return $1
end


puts "\n#####################################################"
puts "# Step 10: TMM normalization of each ERV count file #"
puts "#####################################################\n"

# Open files.
infile = File.open(LIBSIZE, "r")
outfile = File.open(EFFECTLIBSIZE, "w")

# Parsing Library_sizes.txt file.
puts "Collecting read counts data."

infile.readline # Discarding the header line.

infile.each do |line|
  linearray = line.chomp.split("\t")
  sample_name = linearray[0]
  lib_size = linearray[2].to_i
  norm_factor = linearray[3].to_f
  effective_lib_size = lib_size * norm_factor
  effective_lib_size_hash[sample_name] = effective_lib_size
  # puts "#{sample_name}: processed."
  outfile.puts "#{sample_name}\t#{effective_lib_size}"
end

outfile.close
infile.close

puts "Generation of Effective_library_sizes.txt file completed."

puts "\n\nNormalizing each raw ERV count file using TMM-normalzed effective library sizes."

# Creating the output directory
Dir.mkdir(NORMERVCOUNTDIR) unless Dir.exist?(NORMERVCOUNTDIR)

# Find ERVcnt.txt files.
raw_cnt_files = Dir.glob("#{ERVCOUNTDIR}/*.ERVcnt.txt")
puts "Raw count files .ERVcnt found: Number= #{raw_cnt_files.length}"

# Loop
raw_cnt_files.each do |rawcntfile|
  sample_name = get_sample_name(rawcntfile)
  effective_lib_size = effective_lib_size_hash[sample_name].to_f
  # puts "Normalizing #{sample_name}"
  
  infile = File.open("#{rawcntfile}", "r")
  outfile = File.open("#{NORMERVCOUNTDIR}/#{sample_name}.norm.ERVcnt.txt", "w")
  infile.each do |line|
    linearray = line.chomp.split("\t")
    chr = linearray[0]
    start_cor = linearray[1]
    end_cor = linearray[2]
    erv_ID = linearray[3]
    normalized_count = linearray[4].to_i / (effective_lib_size / 1_000_000.0)
    outfile.puts "#{chr}\t#{start_cor}\t#{end_cor}\t#{erv_ID}\t#{normalized_count}"
  end
  outfile.close
  infile.close
  
end

# Completing Step : TMM normalization of each raw ERV count file.
puts "\n\n >>> ERVmap2 Step 10: Normalizing raw ERV counts using the TMM effective library size completed. <<<\n\n"

