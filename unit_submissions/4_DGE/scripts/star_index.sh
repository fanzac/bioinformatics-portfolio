#!/bin/bash
#SBATCH -J star_index
#SBATCH -N 1
#SBATCH -c 8
#SBATCH --mem=48G
#SBATCH -t 04:00:00
#SBATCH -o star_index_%j.out
#SBATCH -e star_index_%j.err

set -euo pipefail

module purge
module load star/2.7.11b

mkdir -p star_index


# Build the STAR genome index:
#   --runMode genomeGenerate  build an index instead of aligning reads
#   --runThreadN              number of threads (matches the 8 cores requested above)
#   --genomeDir               folder where the index files are written
#   --genomeFastaFiles        reference genome sequence (human GRCh38, Ensembl)
#   --sjdbGTFfile             gene annotation (Ensembl release 115), used to add known splice junctions
#   --sjdbOverhang            read length minus 1 (your reads are 63 bp, so 62)
STAR --runMode genomeGenerate \
     --runThreadN 8 \
     --genomeDir star_index \
     --genomeFastaFiles Homo_sapiens.GRCh38.dna_sm.primary_assembly.fa \
     --sjdbGTFfile Homo_sapiens.GRCh38.115.gtf \
     --sjdbOverhang 62
