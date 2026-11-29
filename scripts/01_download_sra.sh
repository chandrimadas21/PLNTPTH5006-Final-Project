#!/bin/bash

#SBATCH --account=PAS3493
#SBATCH --job-name=fp_download
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G
#SBATCH --time=04:00:00
#SBATCH --output=logs/%x-%j.out

set -euo pipefail

# Purpose:
# Download one paired-end metatranscriptomic RNA-seq
# sample from NCBI BioProject PRJNA1072816.

# SRA Toolkit container from the course materials
container="oras://community.wave.seqera.io/library/sra-tools:3.4.1--c9eb93771eedd04e"

# Input accession
run="${1:?Provide an SRA run accession}"

# Define input and output paths
metadata="metadata/samples.tsv"
sra_dir="$PWD/data/sra"
outdir="$PWD/data/raw"
tmpdir="$sra_dir/tmp-${run}-${SLURM_JOB_ID}"
threads="$SLURM_CPUS_PER_TASK"

# Check accession format
if [[ ! "$run" =~ ^SRR[0-9]+$ ]]; then
    echo "Invalid SRA accession: $run" >&2
    exit 1
fi

# Confirm accession is in the selected sample table
if ! awk -F '\t' -v run="$run" \
    'NR > 1 && $1 == run {found=1}
     END {exit !found}' "$metadata"; then
    echo "Accession not found in sample metadata." >&2
    exit 1
fi

# Create output directories
mkdir -p "$sra_dir" "$outdir" "$tmpdir"

# Prevent accidental overwriting
for mate in 1 2; do
    if [[ -e "$outdir/${run}_${mate}.fastq.gz" ||
          -e "$outdir/${run}_${mate}.fastq" ]]; then
        echo "Output already exists for $run" >&2
        exit 1
    fi
done

echo "Starting download for $run"
date


# Define possible SRA archive locations
archive1="$sra_dir/$run/$run.sra"
archive2="$sra_dir/$run/$run/$run.sra"

# Download only if an existing archive is unavailable
if [[ -s "$archive1" || -s "$archive2" ]]; then

    echo "Existing SRA archive found. Skipping download."

else

    apptainer exec --bind "$PWD:$PWD" "$container" \
        prefetch "$run" \
        --output-directory "$sra_dir/$run"

fi

# Identify the actual archive location
if [[ -s "$archive1" ]]; then

    archive="$archive1"

elif [[ -s "$archive2" ]]; then

    archive="$archive2"

else

    echo "SRA archive not found for $run" >&2
    exit 1

fi

echo "Using SRA archive: $archive"

# Convert the actual SRA file into paired-end FASTQ files
apptainer exec --bind "$PWD:$PWD" "$container" \
    fasterq-dump "$archive" \
    --split-files \
    --threads "$threads" \
    --outdir "$outdir" \
    --temp "$tmpdir"


# Confirm both paired-end files exist
test -s "$outdir/${run}_1.fastq"
test -s "$outdir/${run}_2.fastq"

# Compress FASTQ files
gzip "$outdir/${run}_1.fastq"
gzip "$outdir/${run}_2.fastq"

# Verify compressed-file integrity
gzip -t "$outdir/${run}_1.fastq.gz"
gzip -t "$outdir/${run}_2.fastq.gz"

# Report the output
echo "Download and conversion completed for $run"

ls -lh "$outdir/${run}_"*.fastq.gz

date
