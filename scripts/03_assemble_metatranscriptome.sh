#!/bin/bash
#SBATCH --account=PAS3493
#SBATCH --job-name=fp_assembly
#SBATCH --cpus-per-task=8
#SBATCH --mem=64G
#SBATCH --time=12:00:00
#SBATCH --output=logs/%x-%j.out

set -euo pipefail

# Purpose:
# Construct a shared metatranscriptome reference from
# five matched dust sites at 50% and 100% ERH.

# Software container
container="docker://quay.io/biocontainers/spades:3.15.0--h633aebb_0"

# Choose input reads after reviewing FastQC reports
mode="${1:?Provide raw or trimmed}"

# Define paths
metadata="$PWD/metadata/samples.tsv"
assembly_dir="$PWD/results/assembly"
dataset="$assembly_dir/dataset.yaml"
outdir="$assembly_dir/rnaspades"

# Computational resources
threads="${SLURM_CPUS_PER_TASK:-8}"
memory=60

mkdir -p "$assembly_dir"

# Store forward and reverse read paths
left_reads=()
right_reads=()

# Read sample accessions from the metadata table
while IFS=$'\t' read -r run site erh; do

    # Skip the header
    [[ "$run" == "run" ]] && continue

    case "$mode" in

        raw)
            r1="$PWD/data/raw/${run}_1.fastq.gz"
            r2="$PWD/data/raw/${run}_2.fastq.gz"
            ;;

        trimmed)
            r1="$PWD/data/processed/${run}_1_val_1.fq.gz"
            r2="$PWD/data/processed/${run}_2_val_2.fq.gz"
            ;;

        *)
            echo "Provide raw or trimmed." >&2
            exit 1
            ;;

    esac

    # Confirm that both input files exist
    if [[ ! -s "$r1" || ! -s "$r2" ]]; then
        echo "Missing paired-end files for $run" >&2
        exit 1
    fi

    left_reads+=("$r1")
    right_reads+=("$r2")

done < "$metadata"

# Ensure that all ten samples are included
if [[ "${#left_reads[@]}" -ne 10 ]]; then
    echo "Expected ten RNA-seq samples." >&2
    exit 1
fi

# Prevent accidental reuse of an existing assembly
if [[ -e "$outdir" ]]; then
    echo "Assembly output directory already exists." >&2
    exit 1
fi

# Generate the SPAdes YAML dataset file
{
    printf '%s\n' '- type: paired-end'
    printf '%s\n' '  orientation: fr'
    printf '%s\n' '  left reads:'

    for file in "${left_reads[@]}"; do
        printf '    - "%s"\n' "$file"
    done

    printf '%s\n' '  right reads:'

    for file in "${right_reads[@]}"; do
        printf '    - "%s"\n' "$file"
    done

} > "$dataset"

echo "Assembly input mode: $mode"
echo "Number of samples: ${#left_reads[@]}"
cat "$dataset"

echo "Starting rnaSPAdes co-assembly"
date

# Record the software version
apptainer exec --bind "$PWD:$PWD" "$container" \
    rnaspades.py --version

# Assemble the combined RNA-seq dataset
apptainer exec --bind "$PWD:$PWD" "$container" \
    rnaspades.py \
    --dataset "$dataset" \
    --threads "$threads" \
    --memory "$memory" \
    --output "$outdir"

# Verify the assembled transcriptome
test -s "$outdir/transcripts.fasta"

echo "Number of assembled transcripts:"
grep -c '^>' "$outdir/transcripts.fasta"

echo "Metatranscriptome assembly completed"
date
