#!/bin/bash

STAR --runThreadN 12 --runMode genomeGenerate --genomeDir /Volumes/ORANGE/ERVmap2_data/STARgenome_hg38_75nt \
--genomeFastaFiles /Users/toshishioda/genomeReferences/hg38/STARgenome_hg38_input_reference_files/Homo_sapiens.GRCh38.dna.primary_assembly.fa \
--sjdbGTFfile /Users/toshishioda/genomeReferences/hg38/STARgenome_hg38_input_reference_files/Homo_sapiens.GRCh38.81.selected.gtf \
--sjdbOverhang 74
