#!/bin/bash
#SBATCH -J fastqc_multiqc
#SBATCH -N 1
#SBATCH -c 4
#SBATCH --mem=16G
#SBATCH -t 04:00:00
#SBATCH -o fastqc_%j.out
#SBATCH -e fastqc_%j.err

# Stop job from running after error
set -euo pipefail

# Clear previously loaded modules
module purge

# Load Java and Perl (needed by FastQC) and conda (for MultiQC)
module load OpenJDK/27.0.1.1 perl/5.40.0 anaconda3/2024.06

# Activate conda env for multiqc
source activate /courses/BIOL2406.202710/shared/multiqc_env

# Full path to the FastQC executable
FASTQC=/shared/EL9/explorer/fastqc/0.12.1/src/FastQC/fastqc

# Check that input files exist
shopt -s nullglob
files=(fastq_files/*.fastq)
if [ ${#files[@]} -eq 0 ]; then
    echo "No .fastq files found in fastq_files/ (running from $PWD)" >&2
    exit 1
fi

# Create a dir for the fastqc reports
mkdir -p fastqc_reports

# Run fastqc, 4 files at a time
"$FASTQC" -t 4 -o fastqc_reports "${files[@]}"

# Run multiqc on the fastqc_reports
multiqc fastqc_reports -o multiqc_report
