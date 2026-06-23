# NGS QC Pipeline

A Snakemake pipeline for downloading, quality control, and trimming of NGS reads from NCBI SRA.

## Pipeline Steps
1. Fetch SRR accessions from NCBI for a given BioProject
2. Download FASTQs with fasterq-dump
3. Run FastQC on raw reads
4. Aggregate with MultiQC
5. Trim adapters with bbduk (these paramters can be edited in the Snakefile bbduk rule)
6. Re-run FastQC and MultiQC on trimmed reads

## Requirements
- Snakemake
- FastQC
- MultiQC
- BBTools (bbduk)
- SRA Toolkit (fasterq-dump)
- NCBI EDirect (esearch, efetch)

## Usage
```bash
# fetch accessions first
snakemake download_accessions --cores 1

# run full pipeline
snakemake --cores 8
```

## Configuration
Edit `config.yaml` to set your BioProject ID, email, and adapters path. There is currently a placeholder accession number for the BioProject, email, and adapters (Luminex based adapters).

(Ignore .DS_Store)
