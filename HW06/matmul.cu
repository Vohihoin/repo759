#include <cstddef>
#include <cstdio>
#include <iostream>
#include "matmul.cuh"

void matmul(const float* A, const float* B, float* C, size_t n, unsigned int threads_per_block){
    // 1D configuration

    std::size_t totalNumThreads = n*n;
    std::size_t numBlocks = (totalNumThreads + threads_per_block - 1) / ( threads_per_block );
    std::cout << "Num blocks = " << numBlocks << std::endl;


    dim3 gridDim3(numBlocks, 1, 1);
    dim3 blockDim3(static_cast<unsigned int>(threads_per_block), 1, 1);

    std::cout << "Count of threads " << static_cast<unsigned int>(threads_per_block) << std::endl;

    matmul_kernel<<<numBlocks, threads_per_block>>>(A, B, C, n);

    cudaError_t err = cudaGetLastError();        // did the launch itself fail?
    if (err != cudaSuccess)
        fprintf(stderr, "Launch failed: %s\n", cudaGetErrorString(err));

    err = cudaDeviceSynchronize();               // did the kernel fail while running?
    if (err != cudaSuccess)
        fprintf(stderr, "Kernel failed: %s\n", cudaGetErrorString(err));
}

__global__ void matmul_kernel(const float* A, const float* B, float* C, size_t n){
    std::size_t globalIdx = (blockDim.x * blockIdx.x) + threadIdx.x;
    printf("Global thread index = %i\n", globalIdx);

    // Since matrices are nxn, check boundary conditions
    if (globalIdx >= n*n) return;

    // Since stored in row major order and matrices are nxn
    std::size_t xx = globalIdx / n;
    std::size_t yy = globalIdx - (xx * n);

    printf("C[%llu][%llu] = \n", (unsigned long long)xx, (unsigned long long)yy);

    float result = 0.0f;
    for (std::size_t k = 0; k < n; k++){
        result += A[xx*n + k] * B[k*n + yy]; // A[xx][k] * B[k][yy];
    }

    C[globalIdx] = result;
}
