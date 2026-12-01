#!/bin/bash
#SBATCH --job-name=countsJH
#SBATCH --time=02:00:00
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --mem=16G
#SBATCH --output=featureCounts_%j.log
#SBATCH --error=featureCounts_%j.err

set -euo pipefail

module purge
module load anaconda3/2024.06
source activate /courses/BIOL2406.202710/shared/subread_env

# Check that BAM files exist
shopt -s nullglob
bams=(bams/*.bam)
if [ ${#bams[@]} -eq 0 ]; then
    echo "No BAM files found in bams/ (running from $PWD)" >&2
    exit 1
fi

# Generate counts from bam files
featureCounts -a Homo_sapiens.GRCh38.115.gtf \
    -p --countReadPairs \
    -o counts.txt \
    -T 8 \
    "${bams[@]}"
