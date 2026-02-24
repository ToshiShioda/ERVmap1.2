################
# ERVmap2.rb   #
# Toshi Shioda #
################

=begin
This is the main script of ERVmap2.

Step 1:	Raw fastq -> Trim adaptors and low quality regions (trimGalore, FastQC) -> trimmed fastq.
Step 2:	Trimmed fastq -> Align paired-end trimmed fastq to a genome reference sequence (STAR) -> BAM.
Step 3: Raw BAM -> Sort paired-end BAM (sambamba) -> Sorted BAM.
Step 4: Sorted BAM -> Extract uniquely mapped reads (sambamba) -> Uniq BAM.
Step 5: Uniq BAM -> De-duplicate mapped reads (sambamba) -> De-duplicated BAM.
Step 6: De-duplicated BAM -> Culculate reads statistics (sambamba).
Step 7: De-duplicated BAM -> Count unique reads mapped to ERVs (bedtools) -> ERVcnt.
Step 8: ERVcnt -> Consolidate ERV count files into a single tab-delimited spreadsheet -> ERVcounts.txt.
Step 9: ERVcounts.txt -> TMM Normalization (R/Bioconductor edgeR) -> EffectiveLibrarySizes.txt.
Step 10: ERVcnt and EffectiveLibrarySizes.txt -> Normalize ERV counts -> normERVcnt.
Step 11: normERVcnt -> Consolidate normalized ERV counts into a single spreadsheet -> TMMnormaERVcounts.txt.
Step 12: De-duplicated BAM -> Generate bigWig files -> normBigWig.
Step 13: TMMnormERVcounts.txt -> Generate uniq IDs for clustering -> ClusteringCounts.txt

[Dependencies]
bedtools
deeptools
edgeR (R/Bioconductor package)
FastQC
R
STAR (aligner)
sambamba
trimGalore
yaml edgeR (R package)

[Global parameter hash $parameter keys]
working_directory
input_fastq_directory
STAR_genome_directory
genome_fasta_file
genome_gtf_file
input_fastq_read_length

trim_galore
fastQC
R
STAR
sambamba
bedtools
deeptools

trim_galore_multicore
fastQC_multicore
STAR_genome_build_multicore
STAR_run_multicore
sambamba_memory
sambamba_multicore

=end

# Initialize the system. Global parameters are loaded here.
require "./ERVmap2_Step0_system_initialize.rb"

# Step 1: Trimming adaptors and low quality regions using trimGalore.
# require "./ERVmap2_Step1_fastq_trimming.rb"

# Step 2: Aligning trimmed reads to a reference genome using STAR.
# require "./ERVmap2_Step2_align.rb"

# Step 3: Sort raw BAM files using sambamba.
# require "./ERVmap2_Step3_sort.rb"

# Step 4: Extract uniquely mapped reads using sambamba.
# require "./ERVmap2_Step4_uniq.rb"

# Step 5: Deduplicate uniquely mapped reads using sambamba.
# require "./ERVmap2_Step5_dedup.rb"

# Step 6: FlagStat evaluation of dedup BAM files using sambamba.
# require "./ERVmap2_Step6_flagstat.rb"

# Step 7: Count viral RNA in dedup BAM files using bedtools coverage.
# require "./ERVmap2_Step7_count.rb"

# Step 8: Consolidating .ERVcnt.txt files into a single tab-delimited text file.
# require "./ERVmap2_Step8_consolidate.rb"

# Step 9: TMM normalization of raw ERV counts.
# require "./ERVmap2_Step9_normalization.rb"

# Step 10: Generate TMM-normalized normERVcnt.txt files.
# require "./ERVmap2_Step10_TMM_normalization_of_each_ERVcounts.rb"

# Step 11: Consolidating norm.ERVcnt.txt files into a single tab-delimited text file.
require "./ERVmap2_Step11_consolidate_normalized_ERVcnt.rb"

# Step 12: Converting uniquely mapped, deduped BAM files to normalized bigWig files.
# require "./ERVmap2_Step12_bigWig.rb"


puts "\n**** ERVmap2 completed! ****"