# Computational Analysis Protocol

**Project:** Moisture-associated transcriptional profiles in indoor dust: A metatranscriptomic analysis  
**Author:** Chandrima Das  
**Course:** PLNT PTH 5006, Autumn 2026

## 1. Objective and data source

This project examines differences in relative transcript abundance between 50% and 100% equilibrium relative humidity (ERH) in indoor dust. Five matched collection sites provide ten paired-end RNA-seq libraries. The analysis is community-level; taxonomic classification and functional annotation were not completed.

- Original publication: https://doi.org/10.1186/s40168-024-01915-9
- NCBI BioProject: https://www.ncbi.nlm.nih.gov/bioproject/PRJNA1072816
- Original metadata: `metadata/SraRunTable.csv`
- Selected libraries: `metadata/samples.tsv`

| Site | 50% ERH | 100% ERH |
|---|---|---|
| S2 | SRR27901443 | SRR27901441 |
| S3 | SRR27901440 | SRR27901438 |
| S5 | SRR27901459 | SRR27901457 |
| S7 | SRR27901453 | SRR27901450 |
| S8 | SRR27901449 | SRR27901447 |

## 2. Computing environment and data availability

The workflow was executed on the Ohio Supercomputer Center (OSC) under course allocation `PAS3493`, using Bash, Slurm, Apptainer, R and Quarto. Container URIs and Slurm resource requests are specified in the shell scripts.

Existing OSC project: `/fs/ess/PAS3493/people/carbohydrate21/FP`

Raw paired-end FASTQ files: `/fs/ess/PAS3493/people/carbohydrate21/FP/data/raw/`

Other existing outputs (relative to that OSC project):

- `data/processed/`: Trim Galore reads
- `data/primer_filtered/`: final primer-filtered reads
- `data/downsampled/`: assembly input reads
- `results/qc/multiqc_final/`: final QC report and tables
- `results/assembly/rnaspades/transcripts.fasta`: shared assembly
- `results/salmon/`: quantification outputs and index
- `results/expression/`: statistical tables and saved R objects
- `results/figures/`: figures
- `logs/`: Slurm job logs

Raw reads and large intermediate outputs are intentionally excluded from Git. Instructors with access to PAS3493 can use the existing data instead of downloading again. Access depends on OSC filesystem permissions.

For a new run, clone the repository into a separate directory and run all commands from its root. Do not overwrite the completed project. The following commands are a reconstruction of the final workflow from the implemented scripts and saved outputs; a full fresh-clone test has not been performed. In particular, the exact original assembly dataset manifest and early preprocessing command history were not recovered.

```bash
cd /fs/ess/PAS3493/people/$USER
git clone https://github.com/chandrimadas21/PLNTPTH5006-Final-Project.git FP_test
cd FP_test
mkdir -p logs data/{raw,processed,sra,primer_filtered,primer_trimmed,downsampled}
mkdir -p results/qc/{raw,trimmed,primer_filtered,primer_trimmed}
mkdir -p results/{assembly,salmon,expression,figures}
module load gcc/12.3.0 R/4.6.1
```

Use an OSC account with access to the repository and PAS3493. Confirm `apptainer`, `Rscript` and `quarto` are available. Required R packages include tidyverse, here, tximport, DESeq2, jsonlite and knitr; exact versions are recorded in the rendered report. Wait for all jobs in a stage to finish successfully before starting the next stage, except where an explicit Slurm dependency is used. Monitor with `squeue -u "$USER"` and inspect logs and outputs; a job disappearing from the queue does not establish success.

## 3. Sample selection

`00_select_samples.R` selects five matched sites with both humidity treatments based on combined archive sizes to reduce computational demand. Selection did not use expression results, but may introduce sequencing-depth-related bias. The selected metadata are already committed.

```bash
Rscript scripts/00_select_samples.R
cat metadata/samples.tsv
```

Confirm ten libraries and five matched pairs against the table above.

## 4. Raw data acquisition

`01_download_sra.sh` downloads SRA archives and converts them into paired FASTQ files using SRA Toolkit. It checks gzip integrity and refuses to overwrite existing reads. Choose either reuse or download, not both.

To reuse the existing data in a fresh clone (requires sufficient storage and read permission):

```bash
cp /fs/ess/PAS3493/people/carbohydrate21/FP/data/raw/*.fastq.gz data/raw/
```

Alternatively, submit downloads:

```bash
while read -r run site erh; do
    sbatch scripts/01_download_sra.sh "$run"
done < <(tail -n +2 metadata/samples.tsv)
```

Expected: 20 compressed FASTQ files, two per library. All ten libraries were downloaded for the completed analysis.

## 5. Raw quality assessment

FastQC 0.12.1 assesses sequence quality, adapter content, GC content, duplication and overrepresented sequences.

```bash
while read -r run site erh; do
    sbatch scripts/02a_fastqc.sh \
        "data/raw/${run}_1.fastq.gz" \
        "data/raw/${run}_2.fastq.gz" results/qc/raw
done < <(tail -n +2 metadata/samples.tsv)
```

Expected: 20 FastQC reports (HTML and ZIP files for each mate).

## 6. Adapter and quality trimming

Trim Galore 2.3.0 uses paired-end mode, four cores, quality threshold 20 and minimum length 20 bp.

```bash
while read -r run site erh; do
    sbatch scripts/02b_trim_galore.sh \
        "data/raw/${run}_1.fastq.gz" \
        "data/raw/${run}_2.fastq.gz" data/processed
done < <(tail -n +2 metadata/samples.tsv)
```

Expected names follow the observed pilot naming convention: `${run}_1_val_1.fq.gz` and `${run}_2_val_2.fq.gz`. Verify filenames before proceeding.

Optional intermediate QC:

```bash
while read -r run site erh; do
    sbatch scripts/02a_fastqc.sh \
        "data/processed/${run}_1_val_1.fq.gz" \
        "data/processed/${run}_2_val_2.fq.gz" results/qc/trimmed
done < <(tail -n +2 metadata/samples.tsv)
```

## 7. Additional primer filtering

Residual SMART primer-associated sequences were identified during pilot QC. `02d_cutadapt.sh` uses Cutadapt 5.2 to discard a read pair if either mate matches the specified primer or reverse complement, with at least 20 bases of overlap and zero allowed errors. The final quantification used files in `data/primer_filtered/`.

```bash
while read -r run site erh; do
    sbatch scripts/02d_cutadapt.sh \
        "data/processed/${run}_1_val_1.fq.gz" \
        "data/processed/${run}_2_val_2.fq.gz" \
        "data/primer_filtered/${run}_1.fq.gz" \
        "data/primer_filtered/${run}_2.fq.gz"
done < <(tail -n +2 metadata/samples.tsv)
```

`02e_primer_trim.sh` is an alternative primer-trimming script (minimum retained length 20 bp, rather than discarding every primer-containing pair). It is not required for this reconstructed final filtering workflow. The original history does not establish the exact order of the exploratory primer-processing runs.

## 8. Final QC and MultiQC

```bash
while read -r run site erh; do
    sbatch scripts/02a_fastqc.sh \
        "data/primer_filtered/${run}_1.fq.gz" \
        "data/primer_filtered/${run}_2.fq.gz" results/qc/primer_filtered
done < <(tail -n +2 metadata/samples.tsv)
```

After QC jobs finish, aggregate raw and final QC and Trim Galore reports with MultiQC 1.35:

```bash
sbatch scripts/02c_multiqc.sh results/qc/raw \
    results/qc/primer_filtered data/processed results/qc/multiqc_final
```

Expected: `results/qc/multiqc_final/multiqc_report.html` and `multiqc_data/multiqc_fastqc.txt` beneath the same directory. The completed FastQC table contains 40 data rows (20 raw mate files and 20 final mate files). The older `results/qc/multiqc/` report is a pilot report and must not be used for final read retention. Final retention was 281,405,005 of 375,060,724 read pairs (approximately 75.03%).

## 9. Downsampling for assembly

`03a_downsample.sh` uses seqtk with seed 100 for both mates. The intended assembly subset is ten million pairs per library; full retained libraries are used for Salmon. The reconstructed commands below assume primer-filtered reads as input. Verify that mates have equal record counts and identical ordering before sampling.

```bash
while read -r run site erh; do
    sbatch scripts/03a_downsample.sh \
        "data/primer_filtered/${run}_1.fq.gz" \
        "data/primer_filtered/${run}_2.fq.gz" \
        "data/downsampled/${run}_1.fq.gz" \
        "data/downsampled/${run}_2.fq.gz" 10000000
done < <(tail -n +2 metadata/samples.tsv)
```

## 10. Shared de novo assembly

`03b_assemble.sh` uses rnaSPAdes (SPAdes 4.3.0), eight CPUs, a Slurm memory request of 128 GB and an assembler memory setting of 120 GB. Both humidity conditions contribute to a common reference.

The original dataset manifest was not included in the retrieved history. The following generates a replacement manifest in JSON (also valid YAML) with one paired-end library per sample. Paths are resolved at runtime so the manifest can be used in a new project directory. This reconstructed manifest has not been tested against the original assembly.

```bash
python3 - <<'PY'
import csv, json
from pathlib import Path
libraries = []
with open('metadata/samples.tsv') as f:
    for row in csv.DictReader(f, delimiter='\t'):
        run = row['run']
        left = Path(f'data/downsampled/{run}_1.fq.gz').resolve()
        right = Path(f'data/downsampled/{run}_2.fq.gz').resolve()
        assert left.is_file() and right.is_file(), run
        libraries.append({'type': 'paired-end', 'orientation': 'fr',
                          'left reads': [str(left)], 'right reads': [str(right)]})
Path('results/assembly/dataset.yaml').write_text(json.dumps(libraries, indent=2))
PY
sbatch scripts/03b_assemble.sh results/assembly/dataset.yaml \
    results/assembly/rnaspades
```

Expected: `results/assembly/rnaspades/transcripts.fasta`. The existing assembly contains 313,218 sequences, totaling approximately 96.25 Mb, with median length 208 bp and N50 317 bp. Original completed assembly job: 58154950.

Generate the sequence-length table required by the Quarto report (replacement command producing the required `length_bp` column):

```bash
awk 'BEGIN {OFS="\t"; print "transcript_id","length_bp"}
/^>/ {if (id!="") print id,n; id=substr($1,2); n=0; next}
{gsub(/[[:space:]]/, ""); n+=length($0)}
END {if (id!="") print id,n}' \
results/assembly/rnaspades/transcripts.fasta \
> results/expression/transcript_lengths.tsv
```

## 11. Salmon quantification

Salmon 2.12.0 was accessed using `oras://community.wave.seqera.io/library/mmseqs2_salmon_seqtk_spade:d4cd12d659aec7cd`. The final scripts use eight CPUs and 24 GB memory for indexing and quantification. Quantification uses automatic library-type detection (`-l A`) and the full primer-filtered reads, not the assembly subset.

```bash
index_job=$(sbatch --parsable scripts/04a_salmon_index.sh \
    results/assembly/rnaspades/transcripts.fasta results/salmon/index)
index_job=${index_job%%;*}
while read -r run site erh; do
    sbatch --dependency="afterok:${index_job}" \
        --job-name="salmon_${run}" scripts/04b_salmon_quant.sh \
        results/salmon/index \
        "data/primer_filtered/${run}_1.fq.gz" \
        "data/primer_filtered/${run}_2.fq.gz" \
        "results/salmon/${run}"
done < <(tail -n +2 metadata/samples.tsv)
```

After successful completion, verify each `quant.sf` and `aux_info/meta_info.json`:

```bash
while read -r run site erh; do
    test -s "results/salmon/${run}/quant.sf" && \
    test -s "results/salmon/${run}/aux_info/meta_info.json" || \
    echo "Missing output: $run"
done < <(tail -n +2 metadata/samples.tsv)
```

All ten quantification outputs were generated for the completed analysis. Mapping ranged from 50.86% to 88.48%.

## 12. Statistical analysis and final report

From the project root, load the R environment and render:

```bash
module load gcc/12.3.0 R/4.6.1
quarto render analysis/expression_analysis.qmd
```

The report imports Salmon estimates using tximport with `txOut=TRUE` and `countsFromAbundance="lengthScaledTPM"`. Transcripts with counts of at least 10 in at least two libraries are retained. The DESeq2 design is `~ site + erh`, using positive-count size factors (`sfType="poscounts"`). The contrast compares 100% against 50% ERH. Significance is defined by Benjamini-Hochberg adjusted p-value below 0.05. Absolute estimated log2 fold change of at least one is a descriptive threshold, not a separate formal hypothesis test.

The report can reuse existing `results/expression/dds.rds` and `deseq2_results.rds` checkpoints; in a fresh run without them, it fits the model from Salmon outputs. Do not reuse checkpoints from a different dataset or model. The completed analysis retained 103,600 transcripts and identified 40,309 significantly differentially abundant sequences (18,846 higher and 21,463 lower at 100% ERH).

Outputs include read retention, assembly and mapping summaries, PCA, sample correlations, differential abundance, volcano plot and selected-transcript heatmap. The final standalone HTML is `analysis/expression_analysis.html`; selected figures and tables are tracked in `final_outputs/`. The full differential abundance table is available on OSC at `results/expression/DESeq2_results.csv`.

## 13. Historical scripts, limitations and future directions

The older combined scripts `02_qc_preprocess.sh`, `03_assemble_metatranscriptome.sh` and `04_quantify_salmon.sh` document preliminary workflow development. Use the individual scripts described above for the reconstructed final workflow. The original proposal, progress report and annotation plan are retained as historical documentation.

No fungal-specific assignment or functional annotation was completed. Relative abundance differences may reflect community composition, organism-specific transcription, or both. Short and redundant assembled sequences, different mapping efficiencies, the limited number of matched sites and assembly subsampling restrict interpretation. Counts of significant assembled transcripts should not be interpreted as counts of unique genes.

The original project was successfully rendered with the existing OSC outputs. A complete clean-clone rerun has not been performed; the reconstructed early-stage commands and assembly manifest require verification before claiming exact end-to-end reproducibility. Taxonomic and functional annotation are future directions.
