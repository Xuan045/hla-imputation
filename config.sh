#!/usr/bin/bash

# ==============================================================================
# HIBAG HLA Imputation Configuration
# Centralized variables for Bash and R scripts.
# ==============================================================================

# Tool Paths
export PLINK2="/opt/ohpc/Taiwania3/pkg/biology/PLINK2/PLINK_v2.00a3LM_AVX2_16Aug/plink2"
export BCFTOOLS="/opt/ohpc/Taiwania3/pkg/biology/BCFtools/bcftools_v1.13/bin/bcftools"

# Project Environment Variables
export TWB_VER="TWB2"

# Working Directories and Files
export WKDIR="/staging/reserve/jacobhsu/TWB/TWBR11106-05/Phenotypes_TX/hla_imputation/hibag"
export SAMPLE_LIST_DIR="${WKDIR}/../sample_list"
export HLA_CSV="${WKDIR}/twb1492_t1k_hla.csv"

# Input Array File (Genotyped data)
export INPUT_PLINK="/staging/reserve/jacobhsu/TWB/TWB/microarray/TWB2_genotyped_120163/TWB2.hg38.v4"
# For TWB1, you might uncomment this instead:
# export INPUT_PLINK="/staging/reserve/jacobhsu/TWB/TWB/microarray/TWB1/27719/Genotyped/TWB1.hg19"
