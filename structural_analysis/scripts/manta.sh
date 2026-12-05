#!/bin/bash
#SBATCH --job-name=manta_sv
#SBATCH --partition=pibu_el8
#SBATCH --account=class-407009-ws-2026
#SBATCH --cpus-per-task=6
#SBATCH --mem=48G
#SBATCH --time=04:00:00
#SBATCH --output=structural_analysis/logs/manta_run_%j.out
#SBATCH --error=structural_analysis/logs/manta_run_%j.err

set -euo pipefail

PROJECT="/data/users/$USER/CancerGenomics_Practicals"
COURSE="/data/courses/cancergenomics/2026"

IMAGE="$COURSE/containers/manta_1.6.0.sif"
REF="$COURSE/references/Homo_sapiens_assembly38.fasta"
TUMOR="$COURSE/bam/AD2881.recal.bam"
NORMAL="$COURSE/bam/AD2882.recal.bam"

RUN="$PROJECT/structural_analysis/results/manta/workflow"

echo "=== Manta Structural Variant Analysis ==="
echo "Node: $(hostname)"
echo "Start: $(date)"

# Check input files.
for file in "$IMAGE" "$REF" "${REF}.fai" \
            "$TUMOR" "$NORMAL" \
            "${TUMOR%.bam}.bai" "${NORMAL%.bam}.bai"; do
    test -s "$file" || {
        echo "ERROR: Missing file: $file" >&2
        exit 1
    }
done

# Configure Manta using tumor and normal BAM files.
if [ ! -f "$RUN/runWorkflow.py" ]; then
    apptainer exec --bind /data:/data "$IMAGE" \
        configManta.py \
        --normalBam "$NORMAL" \
        --tumorBam "$TUMOR" \
        --referenceFasta "$REF" \
        --runDir "$RUN"
fi

# Execute workflow on the allocated compute node.
apptainer exec --bind /data:/data "$IMAGE" \
    python2 "$RUN/runWorkflow.py" \
    -m local \
    -j 6

echo "=== Manta finished ==="
echo "End: $(date)"

echo "=== Output files ==="
find "$RUN/results/variants" -maxdepth 1 -type f -ls
