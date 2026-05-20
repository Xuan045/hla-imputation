#!/usr/bin/bash
#SBATCH -A MST109178        # Account name/project number
#SBATCH -J twb_hibag_fitting     # Job name
#SBATCH -p ngs92G           # Partition Name 等同PBS裡面的 -q Queue name
#SBATCH -c 14               # 使用的core數 請參考Queue資源設定
#SBATCH --mem=92g           # 使用的記憶體量 請參考Queue資源設定
#SBATCH -o twb_hibag.out.log          # Path to the standard output file
#SBATCH -e twb_hibag.err.log          # Path to the standard error ouput file
#SBATCH --mail-user=    # email
#SBATCH --mail-type=END              # 指定送出email時機 可為NONE, BEGIN, END, FAIL, REQUEUE, ALL

set -e

# Load centralized configuration (this automatically exports the variables to the R environment)
source "/staging/reserve/jacobhsu/TWB/TWBR11106-05/Phenotypes_TX/hla_imputation/hibag/config.sh"

ml biology
ml Anaconda/Anaconda3
conda activate hibag_env

echo "========================================"
echo "Starting HIBAG Model Training for ${TWB_VER}"
echo "========================================"
Rscript "${WKDIR}/02_training.r"

echo "========================================"
echo "Starting HIBAG Model Fitting (Prediction) for ${TWB_VER}"
echo "========================================"
Rscript "${WKDIR}/03_fitting.r"

echo "Workflow completed successfully."
