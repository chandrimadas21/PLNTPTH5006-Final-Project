# Final Project Proposal

Chandrima Das

## Project title

**A reproducible metatranscriptomic analysis of fungal activity in house dust across relative humidity conditions**

## 1. Project description and data

For my Final Project, I plan to develop a reproducible metatranscriptomic RNA-seq workflow to investigate how relative humidity affects fungal transcriptional activity in house dust.

My main biological question is:

**How does increasing relative humidity affect fungal transcriptional activity in house dust?**

I hypothesize that house-dust samples exposed to higher relative humidity will show different overall fungal transcriptional profiles from samples maintained under lower humidity, with greater expression of genes related to fungal growth and metabolic activity.

I will use publicly available paired-end Illumina RNA-seq data from **NCBI BioProject `PRJNA1072816`**. The original experiment included 27 house-dust samples representing nine dust collection sites incubated under three equilibrium relative humidity (ERH) conditions: 50%, 85%, and 100% ERH. The RNA-seq libraries were sequenced using paired-end 2 × 100-bp sequencing.

Because the full dataset is relatively large, I do not plan to analyze all 27 samples for the course project. My current plan is to select a balanced subset of approximately nine samples representing three dust collection sites, with each selected site represented at 50%, 85%, and 100% ERH. This will preserve the experimental comparison while keeping the computational workload manageable.

The raw sequencing data are publicly available through NCBI SRA but are not yet downloaded to my OSC project directory. Before downloading the final subset, I will inspect the SRA metadata and file sizes. If the selected samples are still too large for the course storage or computational limits, I will use a smaller subset or reproducibly downsample the sequencing reads.

The main outputs of the project will include sequencing quality summaries, processed reads, a de novo transcriptome or other appropriate transcript reference, transcript-abundance/count tables, and an R/Quarto report containing exploratory analyses and figures comparing the humidity conditions.

## 2. Planned workflow

My current planned workflow is:

1.  **Select samples and download sequencing data.**\
    I will inspect the metadata for BioProject `PRJNA1072816`, select a balanced subset of samples, and download the selected SRA runs directly to OSC. I plan to write a shell script using the SRA Toolkit in an Apptainer container and submit the downloads as Slurm batch jobs.

2.  **Read quality assessment and trimming.**\
    I will assess the raw paired-end reads using FastQC and perform adapter and quality trimming with Trim Galore or a similar program. These steps will be run with shell scripts as Slurm batch jobs using containers.

3.  **Summarize sequencing quality.**\
    I will use MultiQC to combine FastQC and trimming results across all samples into one quality-control report.

4.  **Metatranscriptome assembly.**\
    Because these are environmental samples containing RNA from a mixed microbial community rather than one organism with a single reference genome, I plan to investigate a de novo transcriptome assembly approach, most likely using Trinity. This step would be run as a Slurm batch job.

5.  **Transcript quantification.**\
    I plan to quantify transcript abundance for each sample against the assembled transcriptome. I am currently considering Salmon because I have already used it in this course, although I will discuss whether Salmon or an alternative such as the RSEM/Bowtie2 approach used in the original study is more appropriate for this project.

6.  **Expression analysis in R/Quarto.**\
    I will import the transcript-count or abundance data into R and create an expression matrix. In a Quarto document, I plan to summarize library sizes and sample-level expression patterns and use PCA or another ordination approach to determine whether samples show separation by ERH condition.

7.  **Differential expression and functional interpretation, if feasible.**\
    If the dataset, course timeline, and annotation allow, I would also like to test for differential expression between ERH conditions. Because samples from the same dust site occur under multiple humidity conditions, I would consider accounting for site in the statistical design. I would then investigate functional information for a manageable set of humidity-associated transcripts, especially genes related to fungal growth or metabolism.

8.  **Document the workflow reproducibly.**\
    All analyses will be performed at OSC. Shell scripts, the README, the protocol, and R/Quarto code will be tracked with Git and pushed to GitHub. Raw sequencing data and large intermediate results will remain at OSC and will be excluded from Git using `.gitignore`.

## 3. Project organization

I plan to organize the project approximately as follows:

``` text
FP/
├── README.md
├── .gitignore
├── doc/
│   ├── proposal.md
│   └── protocol.md
├── data/
│   ├── raw/
│   └── metadata/
├── scripts/
├── results/
└── analysis/
    └── report.qmd
```

The `data/` and large `results/` files will remain on OSC and will not be committed to Git. Scripts, documentation, and analysis code will be version-controlled throughout the project.

## 4. Areas of uncertainty

There are several parts of the project that I have not finalized yet.

First, I still need to inspect the SRA metadata and exact download sizes before deciding on the final number of samples. If the raw data or computational requirements are too large, I may need to reduce the number of samples or reproducibly downsample the reads.

Second, I am still deciding on the most appropriate transcript-quantification approach after de novo assembly. I am considering Salmon because I have experience with it from the course, but the original study used Bowtie2 and RSEM, so I would like guidance on which approach is most suitable for the scope of this project.

Third, functional interpretation is more complicated in a metatranscriptomic dataset than in single-species RNA-seq because the assembled transcripts initially do not have known gene identities or taxonomic assignments. I am therefore not yet sure how extensive the fungal functional annotation will be within the available time. I may limit functional analysis to the most important humidity-associated transcripts.

I also have not yet used all of the R, Quarto, and differential-expression approaches that will be covered during the remaining weeks of the course. I expect to refine the downstream analysis as I learn these methods.

My minimum goal is to complete a reproducible workflow from public sequencing data through QC, transcript assembly/quantification, and exploratory analysis in R/Quarto. Differential expression and functional annotation will be additional goals if they are computationally feasible within the course timeline.

## 5. Why I chose this project

I chose this project because it is directly relevant to the type of research I expect to conduct in my PhD. My research involves indoor environmental exposures and house dust, and I expect to work with environmental metatranscriptomic data.

Using a public NCBI dataset will allow me to learn the computational workflow without depending on my own laboratory data for the course project. More importantly, I hope that the project structure, shell scripts, Slurm workflow, quality-control procedures, and R/Quarto analysis that I develop during the course can later be adapted to my own laboratory datasets.

This project will also give me practice with areas in which I would like to become more independent, particularly working with RNA-seq data at OSC, writing reproducible shell scripts, managing Slurm jobs and containers, using Git/GitHub throughout an analysis, and connecting bioinformatics processing with downstream analysis in R.