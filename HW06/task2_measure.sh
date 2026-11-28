#!/usr/bin/env zsh

#SBATCH -p instruction

#SBATCH --job-name=Task2Measure
#SBATCH --error=Task2Measure.err
#SBATCH --output=Task2Measure.out
#SBATCH --mem=16G
#SBATCH --time=0-00:02:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --gres=gpu:1

# just in case, we load the cuda module for compilation
module load nvidia/cuda

# then we compile the .cu files
nvcc task2.cu stencil.cu -Xcompiler -O3 -Xcompiler -Wall -Xptxas -O3 -std c++17 -o task2

# clear the previous timing files if they exist
: > task2_timing.txt
: > task2_timing.csv

# parameters (no spaces around = in shell assignments)
R=128
threads_per_block=1024
min_exp=10
max_exp=29

# the kernel assumes threads_per_block >= 2R + 1, so refuse to run otherwise
if (( threads_per_block < 2 * R + 1 )); then
    echo "threads_per_block ($threads_per_block) must be >= 2R+1 ($((2 * R + 1)))" >&2
    exit 1
fi

# run the program with n = 2^e for e from min_exp to max_exp
# and save the results into task2_timing.txt and task2_timing.csv
for (( e = min_exp; e <= max_exp; e++ )); do
    n=$((2**e))
    ms=$(./task2 $n $R $threads_per_block | tail -n 1)
    echo "2^$e: $ms ms" >> task2_timing.txt
    echo "$n, $ms" >> task2_timing.csv
done