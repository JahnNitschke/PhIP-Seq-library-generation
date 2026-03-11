#!/bin/bash
#SBATCH -J phipseq2          # A short, recognizable job name (shows up in squeue)
#SBATCH -p normal                 # Partition (queue) for the DRIVER itself
#SBATCH -t 12:00:00               # Max walltime for the DRIVER (not the steps!)
#SBATCH -c 1                      # 1 CPU is enough for the orchestrator
#SBATCH --mem-per-cpu=2G           # ~1–2 GB RAM is plenty for Snakemake’s Python
#SBATCH -o logs/slurm/driver-%j.out
#SBATCH -e logs/slurm/driver-%j.err

set -euo pipefail

#activate snakemake env (contains snakemake and an executor plugin for slurm)
source ~/miniforge3/etc/profile.d/conda.sh
conda activate snakemake

#go to project dir
cd /cluster/work/bewi/members/jnitschke/PhiPSeq/Test5_library_corrected

#create DAG visualisation                                                                                   
snakemake \
  --snakefile workflow/snakefile \
  --profile profiles/slurm \
  --dag | dot -Tpng > dag.png

#launch snakefile
  snakemake \
  --snakefile workflow/snakefile \
  --profile profiles/slurm

