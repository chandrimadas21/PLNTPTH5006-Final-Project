# Moisture-associated transcriptional profiles in indoor dust: A metatranscriptomic analysis

**Author:** Chandrima Das\
**Institution:** The Ohio State University\
**Course:** PLNT PTH 5006_Practical Computing Skills for Omics Data\
**Semester:** Autumn 2026

## Project overview

This project investigates moisture-associated differences in relative transcript abundance in indoor dust using publicly available metatranscriptomic sequencing data.

The original research objective focused on fungal transcriptional responses to moisture. However, because taxonomic and functional annotation were not completed, the final analysis focuses on the assembled dust metatranscriptome as a whole.

## Research question

How does relative transcript abundance in indoor dust differ between 50% and 100% equilibrium relative humidity (ERH)?

## Dataset and experimental design

Public paired-end RNA-seq data were obtained from NCBI BioProject PRJNA1072816.

Ten RNA-seq libraries representing five matched dust collection sites were selected. Each site contributed one library at 50% ERH and one library at 100% ERH.

The paired experimental design allowed differences between humidity conditions to be examined while accounting for variation among collection sites.

## Computational workflow

1.  Sample selection and SRA data acquisition.
2.  Initial read quality assessment using FastQC.
3.  Adapter and quality trimming using Trim Galore.
4.  Additional primer filtering using Cutadapt.
5.  Final quality assessment and MultiQC reporting.
6.  Read downsampling for computationally manageable assembly.
7.  Shared de novo metatranscriptome assembly using rnaSPAdes.
8.  Transcript abundance estimation using Salmon.
9.  Transcript-level abundance import using tximport.
10. Paired differential abundance analysis using DESeq2.
11. Exploratory analysis and scientific visualization in R.
12. Reproducible report generation using Quarto.

## Statistical analysis

Transcripts with estimated counts of at least 10 in at least two libraries were retained for statistical analysis.

The DESeq2 model included collection site and humidity:

`~ site + erh`

The comparison was performed between 100% and 50% ERH using positive-count size factor estimation and Benjamini-Hochberg adjusted p-values.

Statistical significance was defined at an FDR of 0.05. An absolute estimated log2 fold change of at least one was additionally examined as a descriptive effect-size threshold.

## Key findings

| Parameter                       |      Result |
|---------------------------------|------------:|
| RNA-seq libraries               |          10 |
| Matched collection sites        |           5 |
| Original read pairs             | 375,060,724 |
| Retained read pairs             | 281,405,005 |
| Read retention                  |      75.03% |
| Assembled transcripts           |     313,218 |
| Assembly size                   |    96.25 Mb |
| Median transcript length        |      208 bp |
| Assembly N50                    |      317 bp |
| Transcripts retained for DESeq2 |     103,600 |
| Significant transcripts         |      40,309 |
| Higher abundance at 100% ERH    |      18,846 |
| Lower abundance at 100% ERH     |      21,463 |
| PC1 variance explained          |       71.4% |
| PC2 variance explained          |       13.3% |

Salmon mapping efficiency was higher at 100% ERH across all five matched collection sites.

Principal component analysis revealed clear separation between humidity conditions. The paired differential abundance analysis also identified substantial moisture-associated differences in relative transcript abundance.

These results describe assembled transcript sequences rather than unique genes or taxonomically identified fungal transcripts.

## Final report

- [Rendered HTML report](analysis/expression_analysis.html)
- [Quarto analysis source](analysis/expression_analysis.qmd)

The HTML report contains the complete statistical analysis, seven scientific figures, result tables, discussion, limitations, references and R session information.

## Repository structure

- `metadata/`: Sample metadata and SRA accession numbers.
- `scripts/`: Bash, R and Slurm scripts.
- `analysis/`: Quarto source and rendered HTML report.
- `doc/`: Original proposal, protocol, progress report and annotation plan.
- `final_outputs/`: Selected final figures and summary tables.
- `data/`: Raw and processed sequencing reads, excluded from Git.
- `results/`: Computational outputs, excluded from Git.
- `logs/`: Slurm job logs, excluded from Git.

## Computational environment

The computational workflow was implemented on the Ohio Supercomputer Center using Slurm, available software modules and Apptainer containers.

The statistical analysis and report were completed using R and Quarto.

Raw sequencing data, large intermediate files, saved R objects and container images are excluded from Git to maintain a manageable repository size.

## Reproducibility

The repository contains sample metadata, computational scripts, analysis code and the final rendered report.

To render the report after generating the required computational outputs, run the following command from the project root:

`quarto render analysis/expression_analysis.qmd`

Previously generated DESeq2 checkpoints can be reused to avoid unnecessary model fitting. The computational inputs and intermediate files must be available locally or regenerated using the documented workflow.

## Limitations and future directions

The analysis was based on five matched collection sites. Relatively short assembled transcript sequences, possible assembly redundancy and differences in mapping efficiency should be considered when interpreting the results.

Relative abundance estimates cannot establish absolute changes in microbial biomass or transcriptional activity.

Taxonomic classification and functional annotation remain important future steps for identifying fungal-derived transcripts and investigating moisture-associated biological pathways.

## Project status

Completed through community-level transcript abundance analysis, visualization and reproducible reporting.

Fungal-specific taxonomic classification and functional annotation were not completed.

## Data availability and original publication

- [NCBI BioProject PRJNA1072816](https://www.ncbi.nlm.nih.gov/bioproject/PRJNA1072816)
- [Original publication](https://doi.org/10.1186/s40168-024-01915-9)

## Generative AI use

I used ChatGPT (OpenAI) and Claude (Anthropic) to assist with workflow development and refinement, rephrasing sentences, correcting grammatical errors, drafting and revising Bash, Slurm, R, and Quarto code, and troubleshooting computational errors. I executed the computational workflow on OSC, inspected the generated outputs, and reviewed the scientific results.