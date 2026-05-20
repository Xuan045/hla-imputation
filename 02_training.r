library(HIBAG)
library(SeqArray)
library(SNPRelate)
library(dplyr)

# Retrieve environment variables set by config.sh
wkdir <- Sys.getenv("WKDIR")
twb_ver <- Sys.getenv("TWB_VER")
hla_csv <- Sys.getenv("HLA_CSV")

if (wkdir == "" || twb_ver == "" || hla_csv == "") {
    stop("Error: WKDIR, TWB_VER, or HLA_CSV environment variables are not set. Ensure you source config.sh before running this script.")
}

setwd(wkdir)

ref <- ifelse(twb_ver == "TWB1", "hg19", "hg38")

# Convert PLINK files to GDS format
for (s in c("ref", "study")) {
    # Read in the data
    plink_prefix <- paste0(twb_ver, "_xmhc.", s, ".qc")
    gds_file <- paste0(plink_prefix, ".gds")

    # Convert only if the GDS file doesn't already exist to save time
    if (!file.exists(gds_file)) {
        cat("Converting", plink_prefix, "to GDS...\n")
        snpgdsBED2GDS(bed.fn = paste0(plink_prefix, ".bed"),
                    bim.fn = paste0(plink_prefix, ".bim"),
                    fam.fn = paste0(plink_prefix, ".fam"),
                    out.gdsfn = gds_file)
    } else {
        cat("GDS file", gds_file, "already exists, skipping conversion.\n")
    }
}


# Start training
cat("Loading HLA data from:", hla_csv, "\n")
hla <- read.csv(hla_csv)

train_model <- function(locus) {
    # load SNP genotypes from a GDS file
    gds_fn <- paste0(twb_ver, "_xmhc.ref.qc.gds")
    
    # Convert to MHC SNP genotypes
    mhc_snp <- hlaGDS2Geno(gds_fn, assembly=ref)
    hla_obj <- hlaAllele(hla[[paste0(twb_ver, "_ID")]], hla[[paste0("HLA.", locus, ".1")]], hla[[paste0("HLA.", locus, ".2")]], locus=locus, assembly=ref)

    # SNP IDs in the flanking region
    snpid <- hlaFlankingSNP(mhc_snp$snp.id, mhc_snp$snp.position, locus, flank.bp=500*1000, assembly=ref)

    train_geno <- hlaGenoSubset(mhc_snp, snp.id=snpid)

    # fit the model using 16 threads
    set.seed(2025)
    model <- hlaAttrBagging(hla_obj, train_geno, nclassifier=100, nthread=16)
    mobj <- hlaModelToObj(model)
    saveRDS(mobj, file=paste0(twb_ver, "_", locus, "_xmhc.ref_model.rds"))
}

for (locus in c("A", "B", "C", "DPA1", "DPB1", "DQA1", "DQB1", "DRB1")) {
    cat("========================================\n")
    cat("Training locus", locus, "for", twb_ver, "\n")
    cat("========================================\n")
    train_model(locus)
}

cat("Model training completed successfully.\n")
