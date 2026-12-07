#!/usr/bin/env zsh

#SBATCH -p instruction

#SBATCH --job-name=Task1MeasureB
#SBATCH --error=Task1MeasureB.err
#SBATCH --output=Task1MeasureB.out
#SBATCH --mem=16G
#SBATCH --time=0-00:05:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --gres=gpu:1

set -e

module load nvidia/cuda

nvcc task1.cu matmul.cu -Xcompiler -O3 -Xcompiler -Wall -Xptxas -O3 -std c++17 -o task1

> task1_timing_b.txt
printf 'block_dim,int_ms,float_ms,double_ms\n' > task1_timing_b.csv

for block_dim in 2 4 8 16 32; do
    output=$(./task1 16384 "$block_dim")
    output_lines=("${(@f)output}")

    if (( ${#output_lines} != 6 )); then
        print -u2 "Expected six output lines for block_dim=$block_dim, got ${#output_lines}"
        exit 1
    fi

    int_ms=${output_lines[2]}
    float_ms=${output_lines[4]}
    double_ms=${output_lines[6]}
    if [[ -z "$int_ms" || -z "$float_ms" || -z "$double_ms" ]]; then
        print -u2 "Missing timing output for block_dim=$block_dim"
        exit 1
    fi

    printf '%s,%s,%s,%s\n' "$block_dim" "$int_ms" "$float_ms" "$double_ms" >> task1_timing_b.csv
    printf 'block_dim=%s: int=%s ms, float=%s ms, double=%s ms\n' \
        "$block_dim" "$int_ms" "$float_ms" "$double_ms" >> task1_timing_b.txt
done

