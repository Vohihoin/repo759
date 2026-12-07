#!/usr/bin/env zsh

#SBATCH -p instruction

#SBATCH --job-name=Task1Measure
#SBATCH --error=Task1Measure.err
#SBATCH --output=Task1Measure.out
#SBATCH --mem=16G
#SBATCH --time=0-00:05:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --gres=gpu:1

set -e

module load nvidia/cuda

nvcc task1.cu matmul.cu -Xcompiler -O3 -Xcompiler -Wall -Xptxas -O3 -std c++17 -o task1

> task1_timing.txt
printf 'n,int_ms,float_ms,double_ms\n' > task1_timing.csv

for exponent in {5..14}; do
    n=$((2 ** exponent))
    output=$(./task1 "$n" 32)
    output_lines=("${(@f)output}")

    if (( ${#output_lines} != 6 )); then
        print -u2 "Expected six output lines for n=$n, got ${#output_lines}"
        exit 1
    fi

    int_ms=${output_lines[2]}
    float_ms=${output_lines[4]}
    double_ms=${output_lines[6]}
    if [[ -z "$int_ms" || -z "$float_ms" || -z "$double_ms" ]]; then
        print -u2 "Missing timing output for n=$n"
        exit 1
    fi

    printf '2^%s,%s,%s,%s\n' "$exponent" "$int_ms" "$float_ms" "$double_ms" >> task1_timing.csv
    printf 'n=2^%s: int=%s ms, float=%s ms, double=%s ms\n' \
        "$exponent" "$int_ms" "$float_ms" "$double_ms" >> task1_timing.txt
done

