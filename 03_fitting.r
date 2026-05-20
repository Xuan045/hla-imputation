library(HIBAG)
library(SeqArray)
library(dplyr)
library(ggplot2)

# Retrieve environment variables set by config.sh
wkdir <- Sys.getenv("WKDIR")
twb_ver <- Sys.getenv("TWB_VER")

if (wkdir == "" || twb_ver == "") {
    stop("Error: WKDIR or TWB_VER environment variables are not set. Ensure you source config.sh before running this script.")
}

setwd(wkdir)

env_outdir <- Sys.getenv("OUTDIR_PREDICT")
if (env_outdir != "") {
    outdir <- env_outdir
} else {
    outdir <- file.path(wkdir, paste0(twb_ver, "_hla_predictions"))
}

if (!dir.exists(outdir)) {
  dir.create(outdir, recursive = TRUE)
}

# Define the reference genome
ref <- ifelse(twb_ver == "TWB1", "hg19", "hg38")

loci <- c("A", "B", "C", "DPA1", "DPB1", "DQA1", "DQB1", "DRB1")

for (locus in loci) {
  cat("========================================\n")
  cat("Predicting locus:", locus, "\n")
  cat("========================================\n")

  # Load the pre-trained model
  model_file <- file.path(wkdir, paste(twb_ver, locus, "xmhc.ref_model.rds", sep = "_"))
  if (!file.exists(model_file)) {
      cat("Warning: Model file", model_file, "not found. Skipping locus", locus, "...\n")
      next
  }

  model_obj <- readRDS(model_file)
  model <- hlaModelFromObj(model_obj)

  # Load the study genotype data
  env_study_prefix <- Sys.getenv("STUDY_PREFIX")
  if (env_study_prefix != "") {
      study_plink_prefix <- env_study_prefix
  } else {
      study_plink_prefix <- file.path(wkdir, paste0(twb_ver, "_xmhc.study.qc"))
  }
  test_geno <- hlaBED2Geno(
    bed.fn = paste0(study_plink_prefix, ".bed"),
    fam.fn = paste0(study_plink_prefix, ".fam"),
    bim.fn = paste0(study_plink_prefix, ".bim"),
    assembly = ref
  )

  # Predict best-guess genotypes
  pred.guess <- hlaPredict(model, test_geno, type = "response+prob")

  # Save prediction
  output_file <- file.path(outdir, paste(twb_ver, locus, "xmhc.study.guess.csv", sep = "_"))
  write.csv(pred.guess$value, file = output_file, row.names = FALSE)

  # Print the model plot
  plot_file <- file.path(outdir, paste(twb_ver, locus, "xmhc.study.guess.png", sep = "_"))
  png(filename = plot_file, width = 1000, height = 800, res = 150)
  plot(model)
  dev.off()
}

cat("Model fitting (prediction) completed successfully.\n")