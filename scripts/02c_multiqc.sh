#!/bin/bash
#SBATCH --account=PAS3493
#SBATCH --job-name=fp_multiqc
#SBATCH --cpus-per-task=1
#SBATCH --mem=4G
#SBATCH --time=01:00:00
#SBATCH --output=logs/%x-%j.out

set -euo pipefail

# Input and output paths
raw_qc="$1"
trimmed_qc="$2"
trim_reports="$3"
outdir="$4"

container="oras://community.wave.seqera.io/library/multiqc:1.35--562c547b518ebe20"

mkdir -p "$outdir"

apptainer exec --bind "$PWD:$PWD" "$container" \
    multiqc --dirs \
    "$raw_qc" \
    "$trimmed_qc" \
    "$trim_reports" \
    --outdir "$outdir" \
    --force
