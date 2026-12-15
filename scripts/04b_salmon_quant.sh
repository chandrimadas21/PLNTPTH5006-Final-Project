#!/bin/bash
#SBATCH --account=PAS3493
#SBATCH --job-name=fp_salmon_quant
#SBATCH --cpus-per-task=8
#SBATCH --mem=24G
#SBATCH --time=03:00:00
#SBATCH --output=logs/%x-%j.out

set -euo pipefail

index="$1"
r1="$2"
r2="$3"
outdir="$4"

container="oras://community.wave.seqera.io/library/mmseqs2_salmon_seqtk_spade:d4cd12d659aec7cd"

apptainer exec --bind "$PWD:$PWD" "$container" \
    salmon quant \
    -i "$index" \
    -l A \
    -1 "$r1" \
    -2 "$r2" \
    -p "$SLURM_CPUS_PER_TASK" \
    -o "$outdir"

test -s "$outdir/quant.sf"