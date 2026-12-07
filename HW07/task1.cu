#include <cuda_runtime.h>
#include <cstddef>
#include <iostream>
#include <iomanip>

#include "matmul.cuh"

int main() {
    constexpr unsigned int n = 100;
    constexpr unsigned int block_dim = 32;
    const std::size_t elements = static_cast<std::size_t>(n) * n;
    const std::size_t bytes = elements * sizeof(double);

    double* A = nullptr;
    double* B = nullptr;
    double* C = nullptr;

    cudaError_t error = cudaMallocManaged(reinterpret_cast<void**>(&A), bytes);
    if (error == cudaSuccess) {
        error = cudaMallocManaged(reinterpret_cast<void**>(&B), bytes);
    }
    if (error == cudaSuccess) {
        error = cudaMallocManaged(reinterpret_cast<void**>(&C), bytes);
    }
    if (error != cudaSuccess) {
        std::cerr << "Failed to allocate matrices: " << cudaGetErrorString(error) << '\n';
        cudaFree(A);
        cudaFree(B);
        cudaFree(C);
        return 1;
    }

    for (unsigned int row = 0; row < n; ++row) {
        for (unsigned int col = 0; col < n; ++col) {
            const std::size_t index = static_cast<std::size_t>(row) * n + col;
            A[index] = 1;
            B[index] = 1;
            C[index] = 0;
        }
    }

    matmul_3(A, B, C, n, block_dim);
    error = cudaGetLastError();
    if (error == cudaSuccess) {
        error = cudaDeviceSynchronize();
    }

    if (error != cudaSuccess) {
        std::cerr << "Matrix multiplication failed: " << cudaGetErrorString(error) << '\n';
        cudaFree(A);
        cudaFree(B);
        cudaFree(C);
        return 1;
    }

    for (unsigned int row = 0; row < n; ++row) {
        for (unsigned int col = 0; col < n; ++col) {
            const int expected = 100.f;
            if (C[static_cast<std::size_t>(row) * n + col] != expected) {
                std::cerr << "Matrix multiplication produced an incorrect result\n";
                cudaFree(A);
                cudaFree(B);
                cudaFree(C);
                return 1;
            }
        }
    }

	for (unsigned int row = 0; row < n; ++row) {
		for (unsigned int col = 0; col < n; ++col) {
			std::cout << std::fixed << std::setprecision(3) << C[static_cast<std::size_t>(row) * n + col] << ' ';
		}
		std::cout << '\n';
	}

    std::cout << "A and B are 100x100 identity matrices; C = A * B is the identity matrix.\n";
    cudaFree(A);
    cudaFree(B);
    cudaFree(C);
    return 0;
}
