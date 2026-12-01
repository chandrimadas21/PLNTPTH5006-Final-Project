
#!/bin/bash
#SBATCH --account=PAS3493
#SBATCH --job-name=fp_qc
#SBATCH --cpus-per-task=8
#SBATCH --mem=16G
#SBATCH --time=03:00:00
#SBATCH --output=logs/%x-%j.out

set -euo pipefail

# Purpose:
# Assess raw RNA-seq read quality, preprocess paired-end
# reads when necessary, and summarize quality reports.

# Software containers
fastqc_container="oras://community.wave.seqera.io/library/fastqc:0.12.1--104d26ddd9519960"

trim_container="oras://community.wave.seqera.io/library/trim-galore:2.3.0--a56e49e832976df4"

multiqc_container="oras://community.wave.seqera.io/library/multiqc:1.35--562c547b518ebe20"

# Input arguments
mode="${1:?Provide raw, trim, or summary}"
run="${2:-}"

# Define directories
raw_dir="$PWD/data/raw"
processed_dir="$PWD/data/processed"
qc_dir="$PWD/results/qc"

# Create output directories
mkdir -p "$qc_dir"/{raw,trimmed,multiqc}
mkdir -p "$processed_dir"

# Validate sample accession and paired-end input files
if [[ "$mode" == "raw" || "$mode" == "trim" ]]; then

    if ! awk -F '\t' -v run="$run" \
        'NR > 1 && $1 == run {found=1}
         END {exit !found}' metadata/samples.tsv; then

        echo "Accession not found in metadata." >&2
        exit 1
    fi

    r1="$raw_dir/${run}_1.fastq.gz"
    r2="$raw_dir/${run}_2.fastq.gz"

    test -s "$r1"
    test -s "$r2"

fi

echo "Starting QC step: $mode $run"
date

case "$mode" in

    raw)

        # Assess the original sequencing reads
        apptainer exec --bind "$PWD:$PWD" "$fastqc_container" \
            fastqc \
            --threads 2 \
            --outdir "$qc_dir/raw" \
            "$r1" "$r2"

        # Check that both reports were generated
        test -s "$qc_dir/raw/${run}_1_fastqc.zip"
        test -s "$qc_dir/raw/${run}_2_fastqc.zip"

        ;;

    trim)

        # Remove adapters and low-quality bases
        # Thresholds are provisional until raw QC review
        apptainer exec --bind "$PWD:$PWD" "$trim_container" \
            trim_galore \
            --paired \
            --cores 4 \
            --quality 20 \
            --length 20 \
            --output_dir "$processed_dir" \
            "$r1" "$r2"

        # Check trimmed paired-end files
        trimmed_r1="$processed_dir/${run}_1_val_1.fq.gz"
        trimmed_r2="$processed_dir/${run}_2_val_2.fq.gz"

        test -s "$trimmed_r1"
        test -s "$trimmed_r2"

        # Assess quality after trimming
        apptainer exec --bind "$PWD:$PWD" "$fastqc_container" \
            fastqc \
            --threads 2 \
            --outdir "$qc_dir/trimmed" \
            "$trimmed_r1" "$trimmed_r2"

        ;;

    summary)

        # Combine available QC and trimming reports
        apptainer exec --bind "$PWD:$PWD" "$multiqc_container" \
            multiqc \
            "$qc_dir/raw" \
            "$qc_dir/trimmed" \
            "$processed_dir" \
            --outdir "$qc_dir/multiqc" \
            --force

        ;;

    *)

        echo "Usage: $0 {raw|trim|summary} [RUN]" >&2
        exit 1

        ;;

esac

echo "QC step completed: $mode $run"
date
