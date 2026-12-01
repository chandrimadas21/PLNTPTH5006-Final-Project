
# Computational Analysis Protocol

## Project objective

Investigate differences in fungal transcript abundance
between 50% and 100% equilibrium relative humidity (ERH)
in indoor dust using publicly available metatranscriptomic
RNA-seq data.

The analysis accounts for matched dust collection sites
and aims to identify potential moisture-associated fungal
functions.

## 1. Data source

Original publication:
https://doi.org/10.1186/s40168-024-01915-9

NCBI BioProject: PRJNA1072816

SRA metadata:
metadata/SraRunTable.csv

The analysis focuses on five matched dust collection
sites, each represented by one sample at 50% ERH and
one sample at 100% ERH.

## 2. Computing environment

All computational analyses are conducted at the
Ohio Supercomputer Center (OSC).

Course project account: PAS3493

Navigate to the project directory:

mkdir -p logs data/{raw,processed,sra} \
    results/{qc,assembly,salmon,taxonomy,annotation}

```bash
cd /fs/ess/PAS3493/people/carbohydrate21/FP
```

Load the R environment:

```bash
module load gcc/12.3.0 R/4.6.1
```

The workflow uses Bash, Slurm, Apptainer containers,
R and Quarto.

Large sequencing files, computational outputs and logs
are excluded from Git version control.

## 3. Reproducible sample selection

Script: scripts/00_select_samples.R

The sample-selection script filters the original metadata
to retain RNA-seq libraries and identifies sites with
samples at both 50% and 100% ERH.

Five matched sites are selected based on the combined
archive sizes to reduce computational requirements.

This selection is independent of expression results,
although selection by archive size may introduce
sequencing-depth-related bias.

Run:

```bash
Rscript scripts/00_select_samples.R
```

Inspect the selected samples:

```bash
cat metadata/samples.tsv
```

Expected output:
metadata/samples.tsv

The final design includes ten RNA-seq samples from
five matched sites.

Status: Implemented and successfully tested.

## 4. Download and convert SRA sequencing data

Script: scripts/01_download_sra.sh

The script downloads sequencing archives using SRA
Toolkit 3.4.1, converts them into paired-end FASTQ files,
compresses the files and checks gzip integrity.

Run the pilot sample:

```bash
sbatch scripts/01_download_sra.sh SRR27901443
```

Monitor the job:

```bash
squeue -u "$USER"
```

Inspect the output:

```bash
ls -lh data/raw/
```

Expected paired-end output:

- data/raw/SRR27901443_1.fastq.gz
- data/raw/SRR27901443_2.fastq.gz

The original pilot submission encountered an archive
path mismatch. The script was revised to detect the
actual SRA archive location and reuse existing downloads.

The corrected pilot job successfully extracted
40,408,308 read pairs (80,816,616 reads).

Successful Slurm job: 58037478.

Status: Successfully tested on one sample.

The remaining nine samples will be downloaded after
evaluating computational and storage requirements.

## 5. Raw sequencing quality assessment

Script: scripts/02_qc_preprocess.sh

FastQC 0.12.1 is used to assess raw read quality,
GC content, sequence duplication, overrepresented
sequences and adapter contamination.

Run:

```bash
sbatch --cpus-per-task=2 --mem=4G \
    scripts/02_qc_preprocess.sh raw SRR27901443
```

Inspect the quality reports:

```bash
ls -lh results/qc/raw/
```

Extract FastQC summaries:

```bash
for file in results/qc/raw/*_fastqc.zip; do
    echo "$file"
    unzip -p "$file" '*/summary.txt'
done
```

The pilot sample showed good base quality but failed
the adapter-content and overrepresented-sequence modules.

Successful Slurm job: 58056009.

Status: Successfully tested on one sample.

## 6. Read preprocessing and post-trimming QC

Script: scripts/02_qc_preprocess.sh

Trim Galore 2.3.0 is used for paired-end adapter removal
and quality trimming.

Initial parameters:

- Phred quality threshold: 20
- Minimum retained read length: 20 bp

Run:

```bash
sbatch scripts/02_qc_preprocess.sh trim SRR27901443
```

Inspect processed reads and reports:

```bash
ls -lh data/processed/
ls -lh results/qc/trimmed/
```

Inspect post-trimming quality summaries:

```bash
for file in results/qc/trimmed/*_fastqc.zip; do
    echo "$file"
    unzip -p "$file" '*/summary.txt'
done
```

The pilot retained 40,275,892 read pairs, corresponding
to approximately 99.67% of the original read pairs.

Adapter content improved from FAIL to WARN in both
paired-end files.

Residual adapter-associated and overrepresented sequences
require additional investigation before finalizing the
preprocessing strategy.

Successful Slurm job: 58056102.

Status: Successfully tested on one sample.
Preprocessing parameters remain provisional.

## 7. Summarize quality reports

MultiQC 1.35 is used to aggregate raw FastQC,
Trim Galore and post-trimming FastQC reports.

Run:

```bash
sbatch --cpus-per-task=2 --mem=4G \
    --time=00:30:00 \
    scripts/02_qc_preprocess.sh summary
```

Expected output:

results/qc/multiqc/multiqc_report.html

Pilot Slurm job: 58056189.

Status: Successfully tested on one sample.

MultiQC aggregated four FastQC reports and two Trim Galore
reports. The pilot job completed successfully in 18 seconds.

Residual SMART primer-associated sequences remained abundant
after standard adapter trimming. Additional primer-specific
preprocessing will be evaluated before full assembly.

## 8. De novo metatranscriptome assembly

Script: scripts/03_assemble_metatranscriptome.sh

rnaSPAdes will be used to construct a common transcriptome
reference from samples representing both humidity
conditions.

MEGAHIT will be considered as an alternative assembler
if computational limitations prevent rnaSPAdes assembly.

After all required samples have been processed, the
planned assembly command is:

```bash
sbatch scripts/03_assemble_metatranscriptome.sh trimmed
```

Expected output:

results/assembly/rnaspades/transcripts.fasta

The script also supports raw reads as input.

Memory requirements, assembly input size and potential
paired-end downsampling will be evaluated before
submitting the complete assembly job.

Status: Script developed and Bash syntax validated.
Assembly has not yet been executed.

## 9. Transcript abundance quantification

Script: scripts/04_quantify_salmon.sh

Salmon 1.10.3 will quantify transcript abundance in each
sample independently using the shared transcriptome.

Build the transcriptome index:

```bash
sbatch scripts/04_quantify_salmon.sh index
```

After successful index creation, quantify one sample:

```bash
sbatch scripts/04_quantify_salmon.sh \
    quant SRR27901443 trimmed
```

Expected output:

results/salmon/SRR27901443/quant.sf

Repeat quantification for all ten samples after
validating the pilot quantification.

Status: Script developed and Bash syntax validated.
Quantification has not yet been executed.

## 10. Fungal taxonomic classification

Classify assembled transcripts using a broad protein
reference database with taxonomy information.

DIAMOND BLASTX and lowest common ancestor classification
will be evaluated.

Retain confidently classified fungal transcripts and
record unresolved transcripts separately.

See doc/annotation-plan.md for details.

Expected output:

results/taxonomy/fungal_transcript_ids.txt

Status: Planned. Reference database selection and
classification thresholds remain to be established.

## 11. Functional annotation

Predict coding regions and protein sequences using
TransDecoder or another suitable tool.

Evaluate eggNOG-mapper for functional annotation of
predicted fungal proteins.

Preserve transcript identifiers for integration with
abundance and differential expression results.

See doc/annotation-plan.md for details.

Status: Planned. Software and database compatibility
require verification.

## 12. Statistical analysis and visualization

Quarto document:
analysis/expression_analysis.qmd

Required R packages:

- tidyverse 2.0.0
- DESeq2 1.54.0
- tximport 1.42.0
- here 1.0.2

Import sample metadata and validate the paired design.

Import Salmon abundance estimates using tximport and
retain taxonomically classified fungal transcripts.

The proposed DESeq2 design is:

    ~ site + erh

The primary contrast compares 100% ERH against 50% ERH.

Planned outputs include:

- PCA plot
- Differential expression results
- Volcano plot
- Functionally annotated transcript candidates

When Quarto is available, render the document using:

```bash
quarto render analysis/expression_analysis.qmd
```

The downstream analysis chunks are currently disabled
because the necessary biological inputs are unavailable.

Status: Metadata validated and analysis document
developed. Quarto rendering and downstream statistical
analysis remain to be tested.

## 13. Interpretation and limitations

Relative transcript abundance changes may reflect
changes in microbial community composition,
transcriptional regulation, or both.

The selected dataset represents a computationally
manageable subset of the original experiment.

The final workflow will be evaluated for preprocessing
efficiency, assembly quality, quantification accuracy,
taxonomic assignment and statistical assumptions.

No differential expression or functional annotation
results have been generated at this stage.
