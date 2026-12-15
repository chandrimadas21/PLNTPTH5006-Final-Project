#!/bin/bash
#SBATCH --account=PAS3493
#SBATCH --job-name=fp_downsample
#SBATCH --cpus-per-task=2
#SBATCH --mem=4G
#SBATCH --time=01:00:00
#SBATCH --output=logs/%x-%j.out

set -euo pipefail

r1="$1"
r2="$2"
out1="$3"
out2="$4"
n="$5"

container="oras://community.wave.seqera.io/library/seqtk:r93--079a434f17ef2d78"

# Use the same seed to preserve read pairing
apptainer exec --bind "$PWD:$PWD" "$container" \
    seqtk sample -s100 "$r1" "$n" | gzip -1 > "$out1"

apptainer exec --bind "$PWD:$PWD" "$container" \
    seqtk sample -s100 "$r2" "$n" | gzip -1 > "$out2"