#!/usr/bin/bash
#SBATCH -A MST109178        # Account name/project number
#SBATCH -J twb2_array_qc         # Job name
#SBATCH -p ngs92G           # Partition Name 等同PBS裡面的 -q Queue name
#SBATCH -c 14               # 使用的core數 請參考Queue資源設定
#SBATCH --mem=92g           # 使用的記憶體量 請參考Queue資源設定
#SBATCH -o twb2_array_qc.out.log          # Path to the standard output file
#SBATCH -e twb2_array_qc.err.log          # Path to the standard error ouput file
#SBATCH --mail-user=    # email
#SBATCH --mail-type=END              # 指定送出email時機 可為NONE, BEGIN, END, FAIL, REQUEUE, ALL

PLINK2="/opt/ohpc/Taiwania3/pkg/biology/PLINK2/PLINK_v2.00a3LM_AVX2_16Aug/plink2"
BCFTOOLS="/opt/ohpc/Taiwania3/pkg/biology/BCFtools/bcftools_v1.13/bin/bcftools"

WKDIR="/staging/biology/u4432941/hla_imputation/hibag"
SAMPLE_LIST_DIR="/staging/biology/u4432941/hla_imputation/sample_list"
# INPUT="/staging/reserve/jacobhsu/TWB/TWB/microarray/TWB1/27719/Genotyped/TWB1.hg19"
INPUT="/staging/reserve/jacobhsu/TWB/TWB/microarray/TWB2_genotyped_120163/TWB2.hg38.v4"

# Prepare keep file for 1457 samples
awk '{print $1, $1}' "${SAMPLE_LIST_DIR}/n1457_twb2_sample_id.txt" > "${WKDIR}/n1457_twb2.keep.txt"

# reference panel
$PLINK2 \
    --bfile ${INPUT} \
    --keep ${WKDIR}/n1457_twb2.keep.txt \
    --mac 1 \
    --maf 0.05 \
    --geno 0.05 \
    --hwe 1e-5 \
    --snps-only just-acgt \
    --extract range xmhc.hg38.bed \
    --write-snplist \
    --make-bed \
    --out ${WKDIR}/TWB2_n1457_xmhc.ref.qc

# study panel
$PLINK2 \
    --bfile ${INPUT} \
    --remove ${WKDIR}/n1457_twb2.keep.txt \
    --mac 1 \
    --maf 0.05 \
    --geno 0.05 \
    --hwe 1e-5 \
    --snps-only just-acgt \
    --extract range xmhc.hg38.bed \
    --write-snplist \
    --make-bed \
    --out ${WKDIR}/TWB2_n118703_xmhc.study.qc
