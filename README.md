# HIBAG HLA Imputation Pipeline

This repository contains a streamlined workflow for performing HLA imputation on microarray genotyping data (specifically tailored for Taiwan Biobank TWB1/TWB2 datasets) using **HIBAG** (HLA Genotype Imputation with Attribute Bagging).

## Architecture & Configuration

The pipeline has been designed to be highly portable. All absolute paths, tool locations, and dataset versions are centralized in the `config.sh` file. 

Before running any scripts, you **must** configure your environment:
1. Open `config.sh`.
2. Set the `TWB_VER` variable (e.g., `"TWB1"` or `"TWB2"`).
3. Verify the paths for `PLINK2`, the working directory (`WKDIR`), the sample lists, and the input genotyped array data (`INPUT_PLINK`).

The R scripts (`02_training.r` and `03_fitting.r`) automatically load these settings via `Sys.getenv()` so you do not need to modify any paths inside the R code.

## Workflow Scripts

### Step 1: Array Quality Control & Region Extraction
**Script:** `01_array_qc.sh`
- Uses PLINK2 to filter the input microarray data.
- Extracts the extended MHC (xMHC) region based on the reference genome coordinates.
- Splits the data into a **Reference Panel** (used for training) and a **Study Panel** (used for prediction/imputation).

*Run:*
```bash
sbatch 01_array_qc.sh
```

### Step 2 & 3: Model Training and Prediction
**Script:** `02_03_run.sh`
This is a SLURM job submission script that wraps two underlying R scripts:

1. **`02_training.r`**: 
   - Converts the PLINK files to GDS format.
   - Uses the reference panel to train HIBAG models for various HLA loci (A, B, C, DPA1, DPB1, DQA1, DQB1, DRB1) using Attribute Bagging.
   - Saves the trained models as `.rds` files.

2. **`03_fitting.r`**: 
   - Loads the pre-trained `.rds` models.
   - Fits the models against the study panel to predict best-guess HLA genotypes.
   - Outputs the predictions as `.csv` files and generates prediction confidence plots.

*Run:*
```bash
sbatch 02_03_run.sh
```

### Step 4: Predict on a New Cohort (Predict-Only Mode)
**Script:** `04_predict_only.sh`
If you already have trained models (`.rds` files) and simply want to impute HLA types for a **new** PLINK array dataset without retraining, use this script.
- Configures `NEW_STUDY_PLINK` and `NEW_STUDY_OUT_PREFIX` in `config.sh`.
- Automatically applies QC and extracts the MHC region using PLINK2.
- Runs `03_fitting.r` to predict HLA types using the existing models, saving results in an independent `*_new_study_predictions/` folder so it doesn't overwrite your original predictions.

*Run:*
```bash
# Ensure NEW_STUDY_PLINK is set in config.sh, then run:
sbatch 04_predict_only.sh
```

## Dependencies
- **Bash / SLURM**: For job scheduling.
- **PLINK2**: Required for Step 1 and 4.
- **R Packages**: `HIBAG`, `SeqArray`, `SNPRelate`, `dplyr`, `ggplot2`. (These are loaded via the Conda environment `hibag_env` in Step 2).

## Notes on Version Control
A `.gitignore` file is included to prevent large intermediate files (`.bed`, `.bim`, `.fam`, `.gds`, `.rds`) and prediction folders from being tracked by Git, keeping the repository clean and lightweight.
