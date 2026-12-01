#!/bin/bash
#SBATCH --account=PAS3493
#SBATCH --job-name=fp_salmon
#SBATCH --cpus-per-task=8
#SBATCH --mem=24G
#SBATCH --time=03:00:00
#SBATCH --output=logs/%x-%j.out

set -euo pipefail

# Purpose:
# Quantify transcript abundance for each RNA-seq sample
# against the shared metatranscriptome reference.

# Software container
container="docker://quay.io/biocontainers/salmon:1.10.3--h6dccd9a_2"

# Input arguments
mode="${1:?Provide index or quant}"
run="${2:-}"
read_mode="${3:-raw}"

# Define paths
metadata="$PWD/metadata/samples.tsv"
transcripts="$PWD/results/assembly/rnaspades/transcripts.fasta"

salmon_dir="$PWD/results/salmon"
index_dir="$salmon_dir/index"

threads="${SLURM_CPUS_PER_TASK:-8}"

mkdir -p "$salmon_dir"

echo "Starting Salmon: $mode $run"
date

case "$mode" in

    index)

        # Confirm that the transcriptome exists
        test -s "$transcripts"

        # Prevent accidental index replacement
        if [[ -e "$index_dir" ]]; then
            echo "Salmon index directory already exists." >&2
            exit 1
        fi

        # Record the software version
        apptainer exec --bind "$PWD:$PWD" "$container" \
            salmon --version

        # Build a common transcriptome index
        apptainer exec --bind "$PWD:$PWD" "$container" \
            salmon index \
            -t "$transcripts" \
            -i "$index_dir" \
            -p "$threads"

        test -s "$index_dir/versionInfo.json"

        echo "Salmon index successfully created"

        ;;

    quant)

        # Validate the sample accession
        if ! awk -F '\t' -v run="$run" \
            'NR > 1 && $1 == run {found=1}
             END {exit !found}' "$metadata"; then

            echo "Accession not found in metadata." >&2
            exit 1

        fi

        # Select input reads
        case "$read_mode" in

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

        # Validate the inputs
        test -s "$r1"
        test -s "$r2"
        test -s "$index_dir/versionInfo.json"

        # Create sample-specific output path
        outdir="$salmon_dir/$run"

        if [[ -e "$outdir" ]]; then
            echo "Quantification output already exists." >&2
            exit 1
        fi

        # Quantify each sample independently
        apptainer exec --bind "$PWD:$PWD" "$container" \
            salmon quant \
            -i "$index_dir" \
            -l A \
            -1 "$r1" \
            -2 "$r2" \
            -p "$threads" \
            --validateMappings \
            -o "$outdir"

        # Verify the quantification output
        test -s "$outdir/quant.sf"

        echo "Quantification completed for $run"
        head -n 5 "$outdir/quant.sf"

        ;;

    *)

        echo "Usage: $0 index" >&2
        echo "Usage: $0 quant RUN raw|trimmed" >&2
        exit 1

        ;;

esac

echo "Salmon workflow step completed"
date
