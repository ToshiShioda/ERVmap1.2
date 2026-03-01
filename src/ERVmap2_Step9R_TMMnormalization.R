##################
# ERVmap_ruby.rb #
#    Step 9R     #
# Toshi Shioda   #
# September 2019 #
##################

########################################################
# Step 9R: TMM Normalization of ERV counts using edgeR #
# Dependency: Bioconductor package 'edgeR'             #
# Input: <working_directory>/raw_ERV_counts.txt"       #
########################################################

# Install necessary packages if they are not installed.
if (!requireNamespace("yaml", quietly=TRUE)) {
  install.packages("yaml", repos = "https://cloud.r-project.org")
}

if (!requireNamespace("BiocManager", quietly=TRUE)){
  install.packages("BiocManager", repos = "https://cloud.r-project.org")
}

if (!requireNamespace("edgeR", quietly=TRUE)){
  BiocManager::install("edgeR")
}

# Load libraries
library(yaml)
library(edgeR)

# Get configuration data
config_data <- read_yaml("../dat/ERVmap2.yaml")

# Get workind directory
working_directory = config_data$working_directory

# Set working directry to a file containing the input file ERV_counts_with_header.txt.
setwd(working_directory)
print(paste("Setting working directory: ", working_directory))

# Read the input file (raw_ERV_counts.txt: a consolidated raw ERV counts file with a header).
counts <- read.delim("raw_ERV_counts.txt", check.names = FALSE)

# Remove outliers, if appropriate.
# Specify outliers in c(outliers) by column name.
# counts <- subset(counts, select = -c(outliers))

# Prepare row names.
id <- paste(counts$ERV_ID, counts$chromosome, counts$start, counts$end, sep = "_")
row.names(counts) <- id

# Remove non-number columns.
counts2 <- counts[, -(1:4)]

# Display column names
colnames(counts2)

# Create a DGEList data class.
dge <- DGEList(counts = counts2)

# Calculate TMM normalization factors
dge <- calcNormFactors(dge)

# Write sample information.
write.table(dge$samples, file = "Library_sizes.txt", sep = "\t", quote = FALSE)

# Save image.
save.image(file = "ERVmap2.RData")
