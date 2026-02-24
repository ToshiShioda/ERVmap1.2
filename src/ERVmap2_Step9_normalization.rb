################
# ERVmap2.rb   #
#    Step 9    #
# Toshi Shioda #
################

#####################################################################################
# Step 9: TMM normalization using edgeR.                                            #
# Dependency: R (edgeR R/Bioconductor package, yaml R package)                      #
# Input: Raw ERVcounts tab-delimited spreadsheet raw_ERV_counts.txt                 #
# Output: Library_sizes.txt                                                         #
#####################################################################################

=begin

This script expects raw ERV count file raw_ERV_counts.txt in the working directory.
RAWERVCOUNTS = "#{$parameters["working_directory"]}/raw_ERV_counts.txt"

# Data file directories and configuration values
None

# Computational tool directories and configurations
R

=end

# Raw ERV count file directory. This is defined in Step 8.
RAWERVCOUNTS = "#{$parameters["working_directory"]}/raw_ERV_counts.txt" unless defined?(RAWERVCOUNTS)

LIBSIZE = "#{$parameters["working_directory"]}/Library_sizes.txt"


puts "\n###############################################"
puts "# Step 9: TMM normalization of raw ERV counts #"
puts "###############################################\n"

# Calling R script ERVmap2_Step9R_TMMnormalization.R
puts "Calling R script ERVmap2_Step9R_TMMnormalization.R"
puts "Packages edgeR and yaml will be installed automatically if necessary.\n"
`Rscript ERVmap2_Step9R_TMMnormalization.R`

# Replacing the header line: "group lib.size norm.factors" -> "sample group lib_size norm_factors"
lines = File.readlines(LIBSIZE)
lines[0] = "sample\tgroup\tlib_size\tnorm_factors\n"
File.write(LIBSIZE, lines.join)

# Completing Step : TMM normalization of raw ERV counts.
puts "\n\n >>> ERVmap2 Step 9: TMM normalization of raw ERV counts completed. <<<\n\n"
