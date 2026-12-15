#!/bin/bash
#SBATCH --account=PAS3493
#SBATCH --job-name=fp_assembly
#SBATCH --cpus-per-task=8
#SBATCH --mem=128G
#SBATCH --time=12:00:00
#SBATCH --output=logs/%x-%j.out

set -euo pipefail

# Input and output paths
dataset="$1"
outdir="$2"

container="oras://community.wave.seqera.io/library/spades:4.3.0--2b7e4f3176e5aee8"

# Assemble the combined transcriptome
apptainer exec --bind "$PWD:$PWD" "$container" \
    rnaspades.py \
    --dataset "$dataset" \
    -t "$SLURM_CPUS_PER_TASK" \
    -m 120 \
    -o "$outdir"

# Verify assembly output
test -s "$outdir/transcripts.fasta"

echo "Number of assembled transcripts:"
grep -c '^>' "$outdir/transcripts.fasta"