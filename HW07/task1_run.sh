#!/usr/bin/env zsh

#SBATCH -p instruction

#SBATCH --job-name=Task1
#SBATCH --error=Task1.err
#SBATCH --output=Task1.out
#SBATCH --mem=16G
#SBATCH --time=0-00:05:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --gres=gpu:1

module load nvidia/cuda

nvcc task1.cu matmul.cu -Xcompiler -O3 -Xcompiler -Wall -Xptxas -O3 -std c++17 -o task1
./task1 $1 $2