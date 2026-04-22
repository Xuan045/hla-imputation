library(HIBAG)
library(SeqArray)
library(SNPRelate)
library(dplyr)

setwd("/staging/biology/u4432941/hla_imputation/hibag")

twb_ver <- "TWB2"
ref <- ifelse(twb_ver == "TWB1", "hg19", "hg38")


# Convert PLINK files to GDS format
for (s in c("ref", "study")) {
    # Read in the data
    plink_prefix <- paste0(twb_ver, "_xmhc.", s, ".qc")
    gds_file <- paste0(plink_prefix, ".gds")

    # Convert
    snpgdsBED2GDS(bed.fn = paste0(plink_prefix, ".bed"),
                bim.fn = paste0(plink_prefix, ".bim"),
                fam.fn = paste0(plink_prefix, ".fam"),
                out.gdsfn = gds_file)
}


# Start training
hla <- read.csv("/staging/biology/u4432941/hla_imputation/hibag/twb1492_t1k_hla.csv")

train_model <- function(locus) {
    # load SNP genotypes from a GDS file
    gds_fn <- paste0(twb_ver, "_xmhc.ref.qc.gds")
    
    # Convert to MHC SNP genotypes
    mhc_snp <- hlaGDS2Geno(gds_fn, assembly=ref)
    hla <- hlaAllele(hla[[paste0(twb_ver, "_ID")]], hla[[paste0("HLA.", locus, ".1")]], hla[[paste0("HLA.", locus, ".2")]], locus=locus, assembly=ref)

    # SNP IDs in the flanking region
    snpid <- hlaFlankingSNP(mhc_snp$snp.id, mhc_snp$snp.position, locus, flank.bp=500*1000, assembly=ref)

    train_geno <- hlaGenoSubset(mhc_snp, snp.id=snpid)

    # fit the model using 16 threads
    set.seed(2025)
    model <- hlaAttrBagging(hla, train_geno, nclassifier=100, nthread=16)
    mobj <- hlaModelToObj(model)
    saveRDS(mobj, file=paste0(twb_ver, "_", locus, "_xmhc.ref_model.rds"))
}

for (locus in c("A", "B", "C", "DPA1", "DPB1", "DQA1", "DQB1", "DRB1")) {
    print(paste0("Training locus ", locus))
    train_model(locus)
    print(paste0("Training locus ", locus))
}
