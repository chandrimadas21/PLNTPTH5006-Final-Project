#!/bin/bash
#SBATCH --account=PAS3493
#SBATCH --job-name=fp_salmon_index
#SBATCH --cpus-per-task=8
#SBATCH --mem=24G
#SBATCH --time=02:00:00
#SBATCH --output=logs/%x-%j.out

set -euo pipefail

transcripts="$1"
index="$2"

container="oras://community.wave.seqera.io/library/mmseqs2_salmon_seqtk_spade:d4cd12d659aec7cd"

apptainer exec --bind "$PWD:$PWD" "$container" \
    salmon index \
    -t "$transcripts" \
    -i "$index" \
    -p "$SLURM_CPUS_PER_TASK"