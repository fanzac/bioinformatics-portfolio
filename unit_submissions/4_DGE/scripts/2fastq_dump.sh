#!/bin/bash
#SBATCH -J fasterq
#SBATCH -N 1
#SBATCH -c 4
#SBATCH --mem=16G
#SBATCH -t 08:00:00
#SBATCH -o fasterq_%j.out
#SBATCH -e fasterq_%j.err

set -euo pipefail

# Load the SRA Toolkit (use the exact name from: module avail sra)
module purge
module load sratoolkit
#make place for files
mkdir -p fastq_files tmp_fq
#find any SRR.sra files
shopt -s nullglob
files=(sr/SRR*/SRR*.sra sr/*.sra)
# If no .sra files were found, print an error and stop
if [ ${#files[@]} -eq 0 ]; then
    echo "No .sra files found in sr/" >&2
    exit 1
fi

# Loop over every .sra file found
for f in "${files[@]}"; do
    acc=$(basename "$f" .sra)

    # Skip if paired-end or single-end output already exists
    if [ -s "fastq_files/${acc}_1.fastq" ] && [ -s "fastq_files/${acc}_2.fastq" ]; then
        echo "Skipping ${acc}: paired FASTQ files already exist"
        continue
    elif [ -s "fastq_files/${acc}.fastq" ]; then
        echo "Skipping ${acc}: single-end FASTQ file already exists"
        continue
    fi

    echo "Converting ${acc}"
# Convert .sra to FASTQ: --split-3 writes _1/_2 files for paired reads (unpaired reads go in a separate file),
    # using 4 threads, saving to fastq_files, with temp files in tmp_fq
    fasterq-dump --split-3 --threads 4 --outdir fastq_files --temp tmp_fq "$f"
done
