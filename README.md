# House-dust fungal metatranscriptomics

## Project objective

Develop a reproducible metatranscriptomic RNA-seq workflow
to investigate differences in fungal transcriptional profiles
between house dust incubated at 50% and 100% equilibrium
relative humidity (ERH).

## Biological question

How does exposure to high moisture (100% ERH) alter fungal
transcriptional profiles in house dust compared with low
moisture (50% ERH)?

## Dataset and experimental design

Public paired-end Illumina RNA-seq data from NCBI BioProject
PRJNA1072816.

The planned subset consists of ten RNA-seq samples from
five matched dust collection sites, each represented at
50% and 100% ERH.

## Planned workflow

1. Sample selection and SRA download
2. Read quality assessment using FastQC
3. Read preprocessing and MultiQC summary
4. De novo metatranscriptome assembly using rnaSPAdes,
   with MEGAHIT as a potential alternative
5. Transcript quantification using Salmon
6. Taxonomic classification and fungal transcript filtering
7. Functional annotation using eggNOG-mapper
8. Exploratory and differential expression analysis in
   R and Quarto

## Repository structure

- metadata/: sample information and SRA accession numbers
- scripts/: Bash and Slurm scripts
- analysis/: R and Quarto analysis
- doc/: proposal, protocol, and progress report
- data/: raw and processed sequencing reads
- results/: computational analysis outputs
- logs/: Slurm job logs

## Computational environment

Ohio Supercomputer Center (OSC), Pitzer cluster.
Slurm project account: PAS3493.

Software will be accessed using Apptainer containers
and available OSC modules.

Raw sequencing data and large intermediate outputs
are excluded from Git.

## Project status

Final Project 2: workflow development and initial testing.
The complete analysis has not yet been performed.

## Data and publication

NCBI BioProject:
https://www.ncbi.nlm.nih.gov/bioproject/PRJNA1072816

Original publication:
https://doi.org/10.1186/s40168-024-01915-9
