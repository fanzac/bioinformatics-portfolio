#!/bin/bash
#SBATCH -J star_align
#SBATCH -N 1
#SBATCH -c 8
#SBATCH --mem=64G
#SBATCH -t 12:00:00
#SBATCH -o star_align_%j.out
#SBATCH -e star_align_%j.err

# Stop the script on any error, undefined variable, or failed pipe step
set -euo pipefail

#start from a clean environment, load the correct STAR version 
module purge
module load star/2.7.11b

# Input locations (relative to the folder you submit from)
GENOME_DIR=star_index
FASTQ_DIR=fastq_files

mkdir -p bams

shopt -s nullglob
for r1 in ${FASTQ_DIR}/SRR*_1.fastq; do
    sample=$(basename "$r1" _1.fastq)
    r2=${FASTQ_DIR}/${sample}_2.fastq

    # Skip if the mate file is missing
    if [ ! -f "$r2" ]; then
        echo "Missing mate for $sample, skipping" >&2
        continue
    fi

    echo "Aligning ${sample}"
# Align the read pair to the genome:
    #   --genomeDir          STAR index to align against
    #   --readFilesIn        forward and reverse read files
    #   --runThreadN         number of threads (taken from the SLURM -c setting)
    #   --outFileNamePrefix  prefix for all outputs, e.g. bams/SRR1039508_
    #   --outSAMtype         write a BAM file sorted by genome coordinate
    #   --quantMode          also count reads per gene (ReadsPerGene.out.tab), using the GTF from indexing
    #   --limitBAMsortRAM    max RAM (20 GB) for sorting the BAM
    STAR --genomeDir "$GENOME_DIR" \
         --readFilesIn "$r1" "$r2" \
         --runThreadN "$SLURM_CPUS_PER_TASK" \
         --outFileNamePrefix "bams/${sample}_" \
         --outSAMtype BAM SortedByCoordinate \
         --quantMode GeneCounts \
         --limitBAMsortRAM 20000000000
done
