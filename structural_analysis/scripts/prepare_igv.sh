#!/bin/bash
#SBATCH --job-name=prepare_igv
#SBATCH --partition=pibu_el8
#SBATCH --account=class-407009-ws-2026
#SBATCH --cpus-per-task=2
#SBATCH --mem=8G
#SBATCH --time=00:30:00
#SBATCH --output=structural_analysis/logs/prepare_igv_%j.out
#SBATCH --error=structural_analysis/logs/prepare_igv_%j.err

set -euo pipefail

module load SAMtools/1.13-GCC-10.3.0

PROJECT="/data/users/$USER/CancerGenomics_Practicals"
BAMS="/data/courses/cancergenomics/2026/bam"
OUT="$PROJECT/structural_analysis/igv"
BED="$OUT/chr1_inversion_regions.bed"

cd "$PROJECT"

for sample in AD2881 AD2882; do

    echo "Processing $sample..."

    samtools view -b -M \
        -L "$BED" \
        -o "$OUT/${sample}_chr1_inversion.bam" \
        "$BAMS/${sample}.recal.bam"

    samtools index "$OUT/${sample}_chr1_inversion.bam"

    samtools quickcheck -v "$OUT/${sample}_chr1_inversion.bam"

    echo "Reads retained:"
    samtools view -c "$OUT/${sample}_chr1_inversion.bam"

done

echo "=== Output files ==="
ls -lh "$OUT"/*.bam*
