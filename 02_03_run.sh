#!/usr/bin/bash
#SBATCH -A MST109178        # Account name/project number
#SBATCH -J twb2_fitting        # Job name
#SBATCH -p ngs92G           # Partition Name 等同PBS裡面的 -q Queue name
#SBATCH -c 14               # 使用的core數 請參考Queue資源設定
#SBATCH --mem=92g           # 使用的記憶體量 請參考Queue資源設定
#SBATCH -o twb2_fitting.out.log          # Path to the standard output file
#SBATCH -e twb2_fitting.err.log          # Path to the standard error ouput file
#SBATCH --mail-user=    # email
#SBATCH --mail-type=END              # 指定送出email時機 可為NONE, BEGIN, END, FAIL, REQUEUE, ALL

ml biology
ml Anaconda/Anaconda3
conda activate hibag_env

Rscript 02_training.r
Rscript 03_fitting.r
