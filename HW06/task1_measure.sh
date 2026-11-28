#!/usr/bin/env zsh

#SBATCH -p instruction

#SBATCH --job-name=Task1Measure
#SBATCH --error=Task1Measure.err
#SBATCH --output=Task1Measure.out
#SBATCH --mem=16G
#SBATCH --time=0-00:01:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --gres=gpu:1

# just in case, we load the cuda module for compilation
module load nvidia/cuda

# then we compile the .cu file
nvcc task1.cu matmul.cu -Xcompiler -O3 -Xcompiler -Wall -Xptxas -O3 -std c++17 -o task1

# clear the previous timing files if they exist
> task1_timing.txt
> task1_timing.csv

threads_per_block = 1024

# run the program with the argument 2^n iterating n over 5 to 14
# and save these results into two files task1_timing.txt and task1_timing.csv

for n in {5..14}; do
    ms=$(./task1 $((2**n)) $threads_per_block | tail -n 1)
    echo "2^$n: $ms ms" >> task3_timing.txt
    echo "2^$n, $ms" >> task3_timing.csv
done