################
# ERVmap2.rb   #
#    Step 11   #
# Toshi Shioda #
################

#################################################################################################
# Step 11: Consolidating normalized ERV count files into a single document.                     #
# Dependency: none                                                                              #
# Input: Normalized ERV count files <sample_name>.norm.ERVcnt.txt in normERVcounts directory    #
# Output: Consolidated normalized ERVcounts tab-delimited spreadsheet normalized_ERV_counts.txt #
# and normalized_ERV_counts_long_ERV-ID containing ERV IDs combined with their coordinates.     #
#################################################################################################

=begin

This script expects normalized ERV count norm.ERVcnt.txt files in normERVcounts directory
NORMERVCOUNTDIR = "#{$parameters["working_directory"]}/normERVcounts"

# Data file directories and configuration values
None

# Computational tool directories and configurations
None

=end

# Normalized ERV count file directory. This is defined in Step 10.
NORMERVCOUNTDIR = "#{$parameters["working_directory"]}/normERVcounts" unless defined?(NORMERVCOUNTDIR)

NORMERVCOUNTS = "#{$parameters["working_directory"]}/normalized_ERV_counts.txt"
NORMERVCOUNTSLONGID = "#{$parameters["working_directory"]}/normalized_ERV_counts_long_ERV-ID.txt"

# Functions
def get_sample_name(cntfile)
  cntfile =~ /^#{NORMERVCOUNTDIR}\/(.+)\.norm\.ERVcnt\.txt/
  return $1
end

def append_column(cntfile)
  `cut -f 5 #{cntfile} > tmp`
  `paste -d "\t" #{NORMERVCOUNTS} tmp > tmp2; rm tmp`
  `mv tmp2 #{NORMERVCOUNTS}`
end


puts "\n######################################################################################"
puts "# Step 11: Consolidating normalized ERV.cnt count files to normalized_ERV_counts.txt #"
puts "######################################################################################\n"

# Finding normalized ERV count *.norm.ERVcounts.txt files.
cntfiles = Dir.glob("#{NORMERVCOUNTDIR}/*.norm.ERVcnt.txt")
puts "#{cntfiles.size} normalized ERV count files were found."

# Creating output normalized_ERV_counts.txt file containing normalized ERV counts.
# This initial file contains the first four columns of *.norm.ERVcnt.txt.
# These columns are chromosome, start_coordiate, and end-coordinate, and ERV ID.
puts "Creating normalized_ERV_counts.txt file to consolidate normalized ERVcnt data."
`cut -f 1-4 #{cntfiles[0]} > #{NORMERVCOUNTS}`

# Create an array to store sample names.
sample_names = []

# Loop to merge files by columns.
cntfiles.each do |cntfile|
  # puts "Adding data from #{cntfile} to #{NORMERVCOUNTS}"
  sample_names.push(get_sample_name(cntfile))
  append_column(cntfile)
end

# Inserting a header line to #{NORMERVCOUNTS}.
File.open("tmp", "w") do |f|
  f.puts "chromosome\tstart\tend\tERV_ID\t#{sample_names.join("\t")}"
end

puts "Adding a header line to #{NORMERVCOUNTS}"
`cat tmp #{NORMERVCOUNTS} > tmp2`
`mv tmp2 #{NORMERVCOUNTS}; rm tmp`

######################################################################################
# Converting the normalized_ERV_counts.txt to normalized_ERV_counts_long_ERV-ID.txt. #
######################################################################################

infile = File.open(NORMERVCOUNTS, "r")
outfile = File.open(NORMERVCOUNTSLONGID, "w")

# Printing modified header line
headerarray = infile.readline.chomp.split("\t")
outfile.puts("Long_ERV_ID\t" + headerarray[4..-1].join("\t"))

# Loop
infile.each do |line|
  linearray = line.chomp.split("\t")
  long_ERV_ID = "#{linearray[3]}_#{linearray[0]}:#{linearray[1]}-#{linearray[2]}"
  outfile.puts("#{long_ERV_ID}\t" + linearray[4..-1].join("\t"))
end

outfile.close
infile.close


# Completing Step : Consolidating normalized ERV counts.
puts "\n\n >>> ERVmap2 Step 11: Consolidating normalized ERV counts completed. <<<\n\n"
