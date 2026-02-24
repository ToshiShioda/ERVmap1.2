################
# ERVmap2.rb   #
#    Step 8    #
# Toshi Shioda #
################

#####################################################################################
# Step 8: Consolidating raw ERV count files into a single document.                 #
# Dependency: none                                                                  #
# Input: Input: Raw ERV count files <sample_name>.ERVcnt.txt in ERVcounts directory #
# Output: Consolidated raw ERVcounts tab-delimited spreadsheet raw_ERV_counts.txt   #
#####################################################################################

=begin

This script expects raw ERV count .ERVcnt.txt files in ERVcounts directory
ERVCOUNTDIR = "#{$parameters["working_directory"]}/ERVcounts"

# Data file directories and configuration values
None

# Computational tool directories and configurations
None

=end

# Raw ERV count file directory. This is defined in Step 7.
ERVCOUNTDIR = "#{$parameters["working_directory"]}/ERVcounts" unless defined?(ERVCOUNTDIR)

RAWERVCOUNTS = "#{$parameters["working_directory"]}/raw_ERV_counts.txt"

# Functions
def get_sample_name(cntfile)
  cntfile =~ /^#{ERVCOUNTDIR}\/(.+)\.ERVcnt\.txt/
  return $1
end

def append_column(cntfile)
  `cut -f 5 #{cntfile} > tmp`
  `paste -d "\t" #{RAWERVCOUNTS} tmp > tmp2; rm tmp`
  `mv tmp2 #{RAWERVCOUNTS}`
end


puts "\n#######################################################################"
puts "# Step 8: Consolidating raw ERV.cnt count files to raw_ERV_counts.txt #"
puts "#######################################################################\n"

# Finding raw ERV count *.ERVcounts.txt files.
cntfiles = Dir.glob("#{ERVCOUNTDIR}/*.ERVcnt.txt")
puts "#{cntfiles.size} ERV count files were found."

# Creating output raw_ERV_counts.txt file containing raw ERV counts.
# This initial file contains the first four columns of *.ERVcnt.txt.
# These columns are chromosome, start_coordiate, and end-coordinate, and ERV ID.
puts "Creating raw_ERV_counts.txt file to consolidate raw ERVcnt data."
`cut -f 1-4 #{cntfiles[0]} > #{RAWERVCOUNTS}`

# Create an array to store sample names.
sample_names = []

# Loop to merge files by columns.
cntfiles.each do |cntfile|
  # puts "Adding data from #{cntfile} to #{RAWERVCOUNTS}"
  sample_names.push(get_sample_name(cntfile))
  append_column(cntfile)
end

# Inserting a header line to #{RAWERVCOUNTS}.
File.open("tmp", "w") do |f|
  f.puts "chromosome\tstart\tend\tERV_ID\t#{sample_names.join("\t")}"
end

puts "Adding a header line to #{RAWERVCOUNTS}"
`cat tmp #{RAWERVCOUNTS} > tmp2`
`mv tmp2 #{RAWERVCOUNTS}; rm tmp`


# Completing Step : Consolidating raw ERV counts.
puts "\n\n >>> ERVmap2 Step 8: Consolidating raw ERV counts completed. <<<\n\n"
