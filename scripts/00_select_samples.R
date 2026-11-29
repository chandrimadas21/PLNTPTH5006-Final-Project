# Purpose:
# Select five matched dust collection sites for comparison
# of 50% and 100% equilibrium relative humidity (ERH).
#
# Dataset: NCBI BioProject PRJNA1072816
#
# Selection criterion:
# Select five complete site pairs with the smallest
# combined archived sequencing data sizes.

# Load packages
library(tidyverse)

# Define input and output file paths
input_file <- "metadata/SraRunTable.csv"
output_file <- "metadata/samples.tsv"

# Number of matched sites to select
n_sites <- 5

# Read original NCBI metadata
sra <- read_csv(input_file, show_col_types = FALSE)

# Inspect the original dataset
cat("Total sequencing runs:", nrow(sra), "\n")

print(sra |> count(`Assay Type`))

# Retain paired-end metatranscriptomic RNA-seq samples
# from the two selected humidity conditions
rna <- sra |>
  filter(
    BioProject == "PRJNA1072816",
    `Assay Type` == "RNA-Seq",
    LibraryLayout == "PAIRED",
    LibrarySource == "METATRANSCRIPTOMIC",
    str_detect(`Sample Name`, "^S[0-9]+_H(50|100)_RNA$")
  ) |>
  mutate(
    site = str_extract(`Sample Name`, "^S[0-9]+"),
    erh = str_extract(`Sample Name`, "(?<=_H)(50|100)")
  ) |>
  select(
    run = Run,
    site,
    erh,
    bytes = Bytes
  )

# Confirm that there are no duplicate site-treatment
# combinations or duplicate sequencing accessions
stopifnot(
  !anyDuplicated(rna[c("site", "erh")]),
  !anyDuplicated(rna$run),
  all(!is.na(rna$bytes)),
  all(rna$bytes > 0)
)

# Identify complete matched sites and calculate
# the combined archive size for each site
site_summary <- rna |>
  group_by(site) |>
  summarise(
    n_samples = n(),
    n_treatments = n_distinct(erh),
    total_bytes = sum(bytes),
    size_GB = total_bytes / 1e9,
    .groups = "drop"
  ) |>
  filter(
    n_samples == 2,
    n_treatments == 2
  ) |>
  arrange(total_bytes, site)

# Display the complete site pairs ranked by size
cat("\nMatched sites ranked by archive size:\n")

print(site_summary, n = Inf)

# Ensure enough matched sites are available
stopifnot(nrow(site_summary) >= n_sites)

# Select the five smallest complete site pairs
selected_sites <- site_summary |>
  slice_head(n = n_sites)

# Retain both humidity treatments from each selected site
samples <- rna |>
  filter(site %in% selected_sites$site) |>
  arrange(site, as.numeric(erh)) |>
  select(run, site, erh)

# Validate the final experimental design
stopifnot(
  nrow(samples) == 2 * n_sites,
  n_distinct(samples$site) == n_sites,
  sum(samples$erh == "50") == n_sites,
  sum(samples$erh == "100") == n_sites,
  !anyDuplicated(samples$run)
)

# Save selected sample metadata
write_tsv(samples, output_file)

# Display the final selected samples
cat("\nSelected samples:\n")
print(samples, n = Inf)

# Confirm treatment distribution
cat("\nSamples per ERH treatment:\n")
print(samples |> count(erh))

# Report total archive size
cat(
  "\nTotal archive size:",
  round(sum(selected_sites$size_GB), 2),
  "GB\n"
)

cat("Metadata saved to:", output_file, "\n")

# Record R and package versions
sessionInfo()
