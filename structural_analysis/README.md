# Structural Variants and Copy Number Analysis

Cancer Genomics Practical — University of Bern

## Overview

This exercise focuses on identifying somatic structural variants and copy-number alterations from paired tumor-normal whole-genome sequencing data.

The analysis was performed using DELLY, Manta, FACETS Suite, and IGV.

## Dataset

- Tumor: AD2881
- Matched normal: AD2882
- Reference genome: GRCh38 (hg38)

The sequencing data were provided for the Cancer Genomics practical.

## Methods

### Structural variant calling

DELLY and Manta were used to identify candidate somatic structural variants.

DELLY calls were filtered to retain somatic variants passing quality filters. Manta somatic calls were also filtered to retain PASS records.

The results were compared using structural variant types and breakpoint coordinates.

### Copy-number analysis

FACETS Suite (v0.6.0) was used to estimate tumor purity, ploidy, and allele-specific copy-number alterations.

The analysis used the provided SNP pileup file, the hg38 genome build, and the FACETS Suite wrapper.

### Visualization

IGV was used to inspect candidate structural variants in tumor and matched normal sequencing alignments.

## Main Results

### Structural variants

| Result | DELLY | Manta |
|---|---:|---:|
| PASS records | 8 | 17 |
| Events after BND-pair deduplication | 8 | 10 |

A candidate structural rearrangement on chromosome 1 was detected by both tools.

- DELLY: chr1:25,283,643–25,409,778 (INV)
- Manta: chr1:25,283,660–25,409,849 (BND)

IGV inspection identified discordant paired-end reads connecting the two breakpoint regions in the tumor sample.

### FACETS

| Metric | Result |
|---|---:|
| Estimated purity | 0.30 |
| Estimated ploidy | 2.10 |
| Copy-number alteration fraction | 0.15 |
| Number of segments | 277 |

The analysis identified candidate copy-number changes, including chromosome 5p gain and chromosome 17p copy-neutral loss of heterozygosity.

The purity estimate should be interpreted with caution because it remained at 0.30 across different analysis settings.

## Quality Control and Limitations

The initial manual FACETS analysis used the default genome build (hg19), which did not match the GRCh38 reference. The analysis was subsequently repeated with hg38 and the FACETS Suite workflow.

The tumor-normal column order of the provided SNP pileup was not independently verified.

Structural variant calls were based on short-read sequencing. Breakpoint positions, absolute copy-number states, and clonality estimates may contain uncertainty.

## Repository Structure

- `scripts/` — Analysis and comparison scripts
- `results/sv_comparison/` — Structural variant comparison tables
- `results/facets_summary/` — FACETS summary and QC tables
- `figures/` — IGV and FACETS visualizations

The full analysis notebook is submitted separately.

## Tools

- DELLY
- Manta
- FACETS Suite
- SAMtools / BCFtools
- IGV
- Python
