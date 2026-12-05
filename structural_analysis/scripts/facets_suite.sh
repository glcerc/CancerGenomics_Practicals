#!/bin/bash
#SBATCH --job-name=facets_suite
#SBATCH --partition=pibu_el8
#SBATCH --account=class-407009-ws-2026
#SBATCH --cpus-per-task=2
#SBATCH --mem=64G
#SBATCH --time=04:00:00
#SBATCH --output=structural_analysis/logs/facets_suite_%j.out
#SBATCH --error=structural_analysis/logs/facets_suite_%j.err

set -euo pipefail

PROJECT="/data/users/$USER/CancerGenomics_Practicals"
COURSE="/data/courses/cancergenomics/2026"

IMAGE="$COURSE/containers/facets-suite-dev.img"
PILEUP="$COURSE/facets/AD2881__AD2882.snp_pileup.gz"

OUT="$PROJECT/structural_analysis/results/facets_suite"

mkdir -p "$OUT"
cd "$OUT"

echo "=== FACETS Suite ==="
echo "Date: $(date)"
echo "Node: $(hostname)"
echo "Input: $PILEUP"
echo "Genome: hg38"
echo "Mode: two-pass (--everything)"
echo "Output: $OUT"

# Check wrapper availability
apptainer exec --bind /data:/data "$IMAGE" \
    bash -c 'command -v run-facets-wrapper.R'

# Run FACETS Suite
apptainer exec --bind /data:/data "$IMAGE" \
    run-facets-wrapper.R \
    --counts-file "$PILEUP" \
    --sample-id AD2881__AD2882 \
    --directory . \
    --genome hg38 \
    --everything \
    --seed 100

echo "=== FACETS Suite finished ==="
date

find "$OUT" -maxdepth 3 -type f \
    -printf '%P %k KB\n' | head -60
