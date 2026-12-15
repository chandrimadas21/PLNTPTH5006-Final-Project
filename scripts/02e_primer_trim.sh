#!/bin/bash
#SBATCH --account=PAS3493
#SBATCH --job-name=fp_cutadapt
#SBATCH --cpus-per-task=4
#SBATCH --mem=8G
#SBATCH --time=02:00:00
#SBATCH --output=logs/%x-%j.out

set -euo pipefail

# Input and output paths
r1="$1"
r2="$2"
out1="$3"
out2="$4"

# Software container
container="oras://community.wave.seqera.io/library/cutadapt:5.2--7e96173061760bf9"

# Primer motif and reverse complement
primer="AAGCAGTGGTATCAACGCAGAGTAC"
primer_rc="GTACTCTGCGTTGATACCACTGCTT"

# Filter primer-containing read pairs
apptainer exec --bind "$PWD:$PWD" "$container" \
    cutadapt \
    -j "$SLURM_CPUS_PER_TASK" \
    -b "$primer" \
    -B "$primer" \
    -b "$primer_rc" \
    -B "$primer_rc" \
    -O 20 \
    -e 0 \
    --minimum-length 20 \
    --pair-filter=any \
    -o "$out1" \
    -p "$out2" \
    "$r1" "$r2"
