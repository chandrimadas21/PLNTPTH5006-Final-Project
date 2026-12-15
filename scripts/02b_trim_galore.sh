#!/bin/bash
#SBATCH --account=PAS3493
#SBATCH --job-name=fp_trim
#SBATCH --cpus-per-task=8
#SBATCH --mem=8G
#SBATCH --time=02:00:00
#SBATCH --output=logs/%x-%j.out

set -euo pipefail

# Input and output paths
r1="$1"
r2="$2"
outdir="$3"

container="oras://community.wave.seqera.io/library/trim-galore:2.3.0--a56e49e832976df4"

mkdir -p "$outdir"

apptainer exec --bind "$PWD:$PWD" "$container" \
    trim_galore \
    --paired \
    --cores 4 \
    --quality 20 \
    --length 20 \
    --output_dir "$outdir" \
    "$r1" "$r2"
