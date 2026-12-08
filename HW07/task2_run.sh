#!/usr/bin/env zsh

#SBATCH -p instruction

#SBATCH --job-name=Task2
#SBATCH --error=Task2.err
#SBATCH --output=Task2.out
#SBATCH --mem=16G
#SBATCH --time=0-00:01:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --gres=gpu:1

module load nvidia/cuda

nvcc task2.cu reduce.cu -Xcompiler -O3 -Xcompiler -Wall -Xptxas -O3 -std c++17 -o task2
./task2 $1 $2