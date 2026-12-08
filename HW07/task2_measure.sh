#!/usr/bin/env zsh

#SBATCH -p instruction

#SBATCH --job-name=Task2Measure
#SBATCH --error=Task2Measure.err
#SBATCH --output=Task2Measure.out
#SBATCH --mem=16G
#SBATCH --time=0-00:05:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --gres=gpu:1

set -e

module load nvidia/cuda

nvcc task2.cu reduce.cu -Xcompiler -O3 -Xcompiler -Wall -Xptxas -O3 -std c++17 -o task2

> task2_timing.txt
printf 'n,runtime_ms\n' > task2_timing.csv

for exponent in {10..30}; do
    n=$((2 ** exponent))
    output=$(./task2 "$n" 512)
    output_lines=("${(@f)output}")

    if (( ${#output_lines} != 2 )); then
        print -u2 "Expected two output lines for n=$n, got ${#output_lines}"
        exit 1
    fi

    runtime_ms=${output_lines[2]}
    if [[ -z "$runtime_ms" ]]; then
        print -u2 "Missing runtime output for n=$n"
        exit 1
    fi

    printf '%s,%s\n' "2^$exponent" "$runtime_ms" >> task2_timing.csv
    printf 'n=%s: %s ms\n' "2^$exponent" "$runtime_ms" >> task2_timing.txt
done