#!/bin/bash
#SBATCH --job-name=delly_sr
#SBATCH --partition=pibu_el8
#SBATCH --account=class-407009-ws-2026
#SBATCH --cpus-per-task=6
#SBATCH --mem=48G
#SBATCH --time=04:00:00
#SBATCH --output=structural_analysis/logs/delly_sr_%j.out
#SBATCH --error=structural_analysis/logs/delly_sr_%j.err

set -euo pipefail

PROJECT="/data/users/$USER/CancerGenomics_Practicals"
OUT="$PROJECT/structural_analysis/results/delly"
COURSE="/data/courses/cancergenomics/2026"

IMAGE="$COURSE/containers/delly.sif"
REF="$COURSE/references/Homo_sapiens_assembly38.fasta"
TUMOR="$COURSE/bam/AD2881.recal.bam"
NORMAL="$COURSE/bam/AD2882.recal.bam"

mkdir -p "$OUT"

echo "=== DELLY Structural Variant Calling ==="
echo "Node: $(hostname)"
echo "Tumor: $TUMOR"
echo "Normal: $NORMAL"
echo "Start: $(date)"

for file in "$IMAGE" "$REF" "$TUMOR" "$NORMAL"; do
    test -s "$file" || {
        echo "ERROR: Missing input: $file" >&2
        exit 1
    }
done

# Reference and BAM indexes must already exist.
test -s "${REF}.fai" || {
    echo "ERROR: Reference index missing" >&2
    exit 1
}

test -s "${TUMOR%.bam}.bai" || {
    echo "ERROR: Tumor BAM index missing" >&2
    exit 1
}

test -s "${NORMAL%.bam}.bai" || {
    echo "ERROR: Normal BAM index missing" >&2
    exit 1
}

# Structural variant discovery using paired tumor-normal data.
apptainer exec --bind /data:/data "$IMAGE" \
    delly sr \
    -h 6 \
    -t ALL \
    -g "$REF" \
    -o "$OUT/delly_raw.bcf" \
    "$TUMOR" \
    "$NORMAL"

echo "=== Finished ==="
echo "End: $(date)"
ls -lh "$OUT/delly_raw.bcf"
