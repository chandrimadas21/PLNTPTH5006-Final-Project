#!/bin/bash
#SBATCH --account=PAS3493
#SBATCH --job-name=fp_fastqc
#SBATCH --cpus-per-task=2
#SBATCH --mem=4G
#SBATCH --time=01:00:00
#SBATCH --output=logs/%x-%j.out

set -euo pipefail

# Input and output paths
r1="$1"
r2="$2"
outdir="$3"

container="oras://community.wave.seqera.io/library/fastqc:0.12.1--104d26ddd9519960"

mkdir -p "$outdir"

apptainer exec --bind "$PWD:$PWD" "$container" \
    fastqc \
    --threads "$SLURM_CPUS_PER_TASK" \
    --outdir "$outdir" \
    "$r1" "$r2"
