#!/usr/bin/bash
#SBATCH -A MST109178        # Account name/project number
#SBATCH -J twb_predict_only  # Job name
#SBATCH -p ngs92G           # Partition Name 等同PBS裡面的 -q Queue name
#SBATCH -c 14               # 使用的core數 請參考Queue資源設定
#SBATCH --mem=92g           # 使用的記憶體量 請參考Queue資源設定
#SBATCH -o twb_predict_only.out.log
#SBATCH -e twb_predict_only.err.log
#SBATCH --mail-user=
#SBATCH --mail-type=END

set -e

# Load centralized configuration
source "/staging/reserve/jacobhsu/TWB/TWBR11106-05/Phenotypes_TX/hla_imputation/hibag/config.sh"

echo "========================================"
echo "Starting Predict-Only Workflow for ${TWB_VER}"
echo "Input PLINK: ${NEW_STUDY_PLINK}"
echo "Output Prefix: ${NEW_STUDY_OUT_PREFIX}"
echo "========================================"

# 1. Extract MHC region and apply QC
echo "Extracting MHC region with QC..."
$PLINK2 \
    --bfile "${NEW_STUDY_PLINK}" \
    --mac 1 \
    --maf 0.05 \
    --geno 0.05 \
    --hwe 1e-5 \
    --snps-only just-acgt \
    --extract range xmhc.hg38.bed \
    --write-snplist \
    --make-bed \
    --out "${NEW_STUDY_OUT_PREFIX}"

# 2. Run prediction using the existing models
echo "Running HIBAG Prediction..."

ml biology
ml Anaconda/Anaconda3
conda activate hibag_env

# Export variables so 03_fitting.r uses the new study prefix and an independent output folder
export STUDY_PREFIX="${NEW_STUDY_OUT_PREFIX}"
export OUTDIR_PREDICT="${WKDIR}/${TWB_VER}_new_study_predictions"

Rscript "${WKDIR}/03_fitting.r"

echo "Predict-Only Workflow completed successfully."
