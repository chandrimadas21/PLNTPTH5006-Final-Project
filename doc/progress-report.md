
# Final Project Progress Report (FP2)

**Author:** Chandrima Das

**Course:** PLNTPTH 5006 – Practical Computing Skills for Omics Data

**Date:** November 30, 2026

## 1. Project overview

My final project investigates moisture-associated differences
in fungal transcript abundance in indoor dust using publicly
available metatranscriptomic RNA-seq data from NCBI BioProject
PRJNA1072816.

Following feedback on my original proposal, I have refined
the experimental design to compare samples incubated at
50% and 100% equilibrium relative humidity (ERH).

I selected five matched dust collection sites, resulting
in ten RNA-seq libraries, with five samples representing
each humidity condition.

The primary objective is to develop a reproducible workflow
for identifying fungal transcripts and investigating their
potential biological functions under different moisture
conditions.

This project is particularly relevant to my doctoral research,
which investigates fungal activity and environmental exposures
in indoor dust.

## 2. Progress to date

### Sample selection and experimental design

I developed an R script to filter the original SRA metadata,
identify RNA-seq libraries, and select dust collection sites
with samples available at both humidity conditions.

Five matched sites were selected based on their combined
SRA archive sizes to make the project computationally
manageable. Selection was independent of gene expression
results, although potential sequencing-depth-related bias
will need to be considered.

The selected metadata contain ten unique RNA-seq accessions
from five sites: S2, S3, S5, S7, and S8.

I successfully validated the balanced experimental design
in R.

### Sequencing data acquisition

I developed a Slurm-based Bash script using SRA Toolkit
3.4.1 to download sequencing archives, convert them into
paired-end FASTQ files, compress the files, and verify
gzip integrity.

The initial pilot job encountered an error because the
downloaded SRA archive was stored in an unexpected nested
directory.

I investigated the problem using vdb-dump, confirmed that
the archive contained nucleotide sequences and quality
scores, and modified the script to identify the correct
archive path and reuse existing downloads.

The corrected pilot job successfully processed sample
SRR27901443, representing site S2 at 50% ERH.

The pilot produced 40,408,308 read pairs, corresponding
to 80,816,616 sequencing reads.

The successful retry completed in 41 minutes and
30 seconds (Slurm job 58037478).

### Quality assessment and read preprocessing

I developed a Bash script incorporating FastQC, Trim Galore,
and MultiQC for paired-end read quality assessment and
preprocessing.

Initial FastQC analysis indicated good overall base quality,
but both read files failed the adapter-content and
overrepresented-sequence modules.

I therefore performed a pilot trimming analysis using
Trim Galore with an initial Phred quality threshold of
20 and a minimum retained read length of 20 bp.

The preprocessing workflow retained 40,275,892 read pairs,
approximately 99.67% of the original pairs.

Post-trimming FastQC showed improvement in adapter content
from FAIL to WARN in both read files.

However, several overrepresented sequences associated with
library-preparation primers remained abundant after trimming.
This indicates that the standard adapter-removal procedure
may require further optimization before assembly.

The GC-content and duplication-related flags will also be
interpreted in the context of a mixed microbial community
rather than automatically treated as sequencing errors.

Raw FastQC completed in 3 minutes and 57 seconds.
Trimming and post-trimming FastQC completed in 6 minutes
and 39 seconds.

I also successfully generated a MultiQC report containing
four FastQC reports and two Trim Galore reports.

### Assembly and transcript quantification

I developed a draft rnaSPAdes assembly script that reads
the selected sample metadata, verifies the availability
of paired-end reads, and generates a YAML dataset file
for combined transcriptome assembly.

The proposed approach is to construct a shared transcriptome
reference using samples from both humidity conditions.

I also developed a Salmon script that supports transcriptome
indexing and independent transcript abundance quantification
for each sample.

Both scripts passed Bash syntax validation, but full
execution has not yet been attempted.

### Taxonomic classification and functional annotation

I developed a preliminary annotation plan to distinguish
fungal transcripts from non-fungal and unresolved transcripts.

DIAMOND BLASTX against a broad protein reference database
with taxonomy information is a candidate approach for
taxonomic classification.

Following fungal transcript identification, I plan to
evaluate TransDecoder for coding-region prediction and
eggNOG-mapper for functional annotation.

Reference database availability, assignment thresholds,
and computational requirements still need to be evaluated.

### Statistical analysis and reproducibility

I prepared a Quarto document incorporating sample metadata
validation, transcript abundance import using tximport,
DESeq2 analysis, PCA, and volcano plot visualization.

The proposed statistical design is:

    ~ site + erh

This design accounts for differences among matched dust
collection sites while estimating the humidity-associated
effect.

I installed and verified the required R packages:

- tidyverse 2.0.0
- DESeq2 1.54.0
- tximport 1.42.0
- here 1.0.2

The experimental design has been successfully validated.
Downstream analysis chunks remain disabled until assembly,
quantification, and taxonomic classification outputs become
available.

Quarto rendering has not yet been verified in the current
computing environment.

## 3. Overview of developed and envisioned scripts

| Script or document | Purpose | Current status |
|---|---|---|
| scripts/00_select_samples.R | Select matched RNA-seq samples from SRA metadata | Developed and tested |
| scripts/01_download_sra.sh | Download, convert, compress, and validate sequencing reads | Pilot tested |
| scripts/02_qc_preprocess.sh | Raw FastQC, paired-end trimming, post-trimming FastQC, and MultiQC | Pilot tested |
| scripts/03_assemble_metatranscriptome.sh | Generate a shared transcriptome using rnaSPAdes | Draft developed; syntax validated |
| scripts/04_quantify_salmon.sh | Build a transcriptome index and quantify each sample independently | Draft developed; syntax validated |
| scripts/05_classify_transcripts.sh (planned) | Identify fungal, non-fungal, and unresolved transcripts | Planned |
| scripts/06_annotate_functions.sh (planned) | Predict coding regions and perform functional annotation | Planned |
| analysis/expression_analysis.qmd | Metadata validation, tximport, DESeq2, PCA, and visualization | Draft developed; metadata independently validated |
| doc/annotation-plan.md | Document the proposed classification and annotation approach | Developed |
| doc/protocol.md | Document reproducible analysis commands and workflow status | Developed |

The planned annotation scripts may be revised depending on
the final software and database choices.

## 4. Remaining tasks

- Investigate residual primer-associated sequences and
  optimize the preprocessing strategy.
- Evaluate whether the automatic poly-G trimming setting
  is appropriate for the sequencing platform.
- Download and process the remaining nine RNA-seq libraries.
- Generate and review combined quality reports for all samples.
- Evaluate memory, runtime, and storage requirements for
  transcriptome assembly.
- Consider reproducible paired-end downsampling for assembly
  if required by computational constraints.
- Execute rnaSPAdes and evaluate assembly quality.
- Evaluate MEGAHIT as an alternative if rnaSPAdes is
  computationally impractical.
- Build the Salmon index and quantify all ten samples.
- Review mapping rates and inferred library types.
- Identify suitable taxonomic reference databases on OSC.
- Develop and test fungal transcript classification scripts.
- Evaluate coding-region prediction and eggNOG annotation.
- Complete transcript-level differential expression analysis.
- Integrate expression results with functional annotations.
- Generate PCA, volcano plots, and biologically interpretable
  summaries.
- Verify Quarto rendering and finalize the reproducible report.

## 5. Response to feedback on the original proposal

### Selection of humidity conditions and biological replication

Following the recommendation to compare 50% and 100% ERH
with at least five samples per condition, I restricted the
analysis to ten RNA-seq libraries from five matched sites.

This provides a balanced experimental design and allows
site-level variation to be accounted for during statistical
analysis.

### Transcriptome assembly

Following the suggestion to consider rnaSPAdes or MEGAHIT
instead of Trinity, I selected rnaSPAdes as the primary
assembler because it is designed for RNA-seq transcriptome
reconstruction.

MEGAHIT remains a possible alternative if computational
limitations prevent successful assembly.

### Transcript quantification

I retained Salmon for transcript abundance quantification.
Each sample will be quantified independently against a
shared transcriptome reference to maintain biological
replication and consistent transcript identifiers.

### Identification of fungal transcripts

Following the recommendation to classify assembled
transcripts and exclude non-fungal sequences, I added
an explicit taxonomic classification stage.

Unresolved transcripts will be recorded separately rather
than automatically classified as fungal.

### Functional annotation

Following the recommendation to use eggNOG-mapper, I
incorporated an orthology-based functional annotation
approach into the revised workflow.

The final annotations will be linked with the transcript
abundance and differential expression results.

## 6. Current challenges and questions

The main challenge is balancing the computational demands
of metatranscriptomic assembly and annotation with the
available course computing allocation.

I would appreciate guidance on the following:

- Whether a suitable broad protein reference database
  with taxonomy information is already available on OSC.
- Whether eggNOG-mapper databases are available through
  an existing shared resource.
- Whether reproducible paired-end downsampling would be
  appropriate for generating the shared transcriptome
  reference if full assembly is computationally impractical.

The pilot quality assessment also revealed residual
primer-associated sequences after standard adapter trimming.
I plan to investigate these sequences before applying
the final preprocessing strategy to the remaining samples.

## 7. Repository organization and reproducibility

The project repository contains separate directories for
metadata, scripts, documentation, analysis, sequencing
data, computational results, and Slurm logs.

Large sequencing files, intermediate outputs, and logs
are excluded from Git version control.

I have used meaningful Git commits throughout the project
to document changes to the experimental design, script
development, troubleshooting, and analysis planning.

The workflow combines Bash, Slurm, Apptainer, R, and Quarto,
and builds directly on the computational skills developed
throughout the course.

At this stage, the sequencing acquisition and preprocessing
workflow has been successfully tested using one RNA-seq
library. Assembly, taxonomic classification, functional
annotation, and differential expression analysis remain
to be completed.

## References

Original study:
https://doi.org/10.1186/s40168-024-01915-9

NCBI BioProject:
https://www.ncbi.nlm.nih.gov/bioproject/PRJNA1072816

Project repository:
https://github.com/chandrimadas21/PLNTPTH5006-Final-Project
