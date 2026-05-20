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

set -e

# Load configuration
source "/staging/reserve/jacobhsu/TWB/TWBR11106-05/Phenotypes_TX/hla_imputation/hibag/config.sh"

echo "========================================"
echo "Starting Array QC for ${TWB_VER}"
echo "Input PLINK: ${INPUT_PLINK}"
echo "========================================"

# Prepare keep file for reference samples
awk '{print $1, $1}' "${SAMPLE_LIST_DIR}/n1457_${TWB_VER,,}_sample_id.txt" > "${WKDIR}/n1457_${TWB_VER,,}.keep.txt"

# 1. Reference panel extraction
echo "Extracting reference panel..."
$PLINK2 \
    --bfile "${INPUT_PLINK}" \
    --keep "${WKDIR}/n1457_${TWB_VER,,}.keep.txt" \
    --mac 1 \
    --maf 0.05 \
    --geno 0.05 \
    --hwe 1e-5 \
    --snps-only just-acgt \
    --extract range xmhc.hg38.bed \
    --write-snplist \
    --make-bed \
    --out "${WKDIR}/${TWB_VER}_n1457_xmhc.ref.qc"

# 2. Study panel extraction
echo "Extracting study panel..."
$PLINK2 \
    --bfile "${INPUT_PLINK}" \
    --remove "${WKDIR}/n1457_${TWB_VER,,}.keep.txt" \
    --mac 1 \
    --maf 0.05 \
    --geno 0.05 \
    --hwe 1e-5 \
    --snps-only just-acgt \
    --extract range xmhc.hg38.bed \
    --write-snplist \
    --make-bed \
    --out "${WKDIR}/${TWB_VER}_n118703_xmhc.study.qc"

echo "Array QC completed successfully."
