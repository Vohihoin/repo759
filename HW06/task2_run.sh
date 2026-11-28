#!/usr/bin/env zsh

#SBATCH -p instruction

#SBATCH --job-name=Task2Run
#SBATCH --error=Task2Run.err
#SBATCH --output=Task2Run.out
#SBATCH --mem=16G
#SBATCH --time=0-00:00:30
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --gres=gpu:1

# just in case, we load the cuda module for compilation
module load nvidia/cuda

# then we compile the .cu files
# -I. is needed because task2.cu uses #include <stencil.cuh> (angle brackets)
nvcc task2.cu stencil.cu -Xcompiler -O3 -Xcompiler -Wall -Xptxas -O3 -std c++17 -o task2

# and then we run the command: ./task2 <n> <R> <threads_per_block>
./task2 $1 $2 $3