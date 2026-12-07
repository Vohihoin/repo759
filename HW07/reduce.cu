#include "reduce.cuh"

#include <cuda_runtime.h>

#include <stdexcept>
#include <string>

namespace {

void check_cuda(cudaError_t error, const char* operation) {
    if (error != cudaSuccess) {
        throw std::runtime_error(std::string(operation) + ": " +
                                 cudaGetErrorString(error));
    }
}

unsigned int blocks_for(unsigned int n, unsigned int threads_per_block) {
    const unsigned long long elements_per_block =
        2ULL * static_cast<unsigned long long>(threads_per_block);
    return static_cast<unsigned int>(
        (static_cast<unsigned long long>(n) + elements_per_block - 1) /
        elements_per_block);
}

}  // namespace

__global__ void reduce_kernel(float *g_idata, float *g_odata, unsigned int n) {
    extern __shared__ float shared_data[];

    const unsigned int thread = threadIdx.x;
    const unsigned long long first =
        static_cast<unsigned long long>(blockIdx.x) * (2ULL * blockDim.x) +
        thread;
    const unsigned long long second = first + blockDim.x;

    float sum = 0.0f;
    if (first < n) {
        sum += g_idata[first];
    }
    if (second < n) {
        sum += g_idata[second];
    }
    shared_data[thread] = sum;
    __syncthreads();

    unsigned int active = blockDim.x;
    while (active > 1) {
        const unsigned int stride = (active + 1) / 2;
        if (thread < active - stride) {
            shared_data[thread] += shared_data[thread + stride];
        }
        __syncthreads();
        active = stride;
    }

    if (thread == 0) {
        g_odata[blockIdx.x] = shared_data[0];
    }
}

__host__ void reduce(float **input, float **output, unsigned int N,
                     unsigned int threads_per_block) {
    if (input == nullptr || output == nullptr || *input == nullptr ||
        *output == nullptr) {
        throw std::invalid_argument("reduce requires non-null device arrays");
    }
    if (N == 0) {
        throw std::invalid_argument("reduce requires at least one input element");
    }
    if (threads_per_block == 0) {
        throw std::invalid_argument("threads_per_block must be greater than zero");
    }

    const unsigned int first_blocks = blocks_for(N, threads_per_block);
    const bool aliases = *input == *output;
    float *scratch = nullptr;

    try {
        if (first_blocks > 1 || aliases) {
            check_cuda(cudaMalloc(&scratch,
                                  static_cast<size_t>(first_blocks) *
                                      sizeof(float)),
                       "cudaMalloc");
        }

        float *current = *input;
        unsigned int current_count = N;
        float *destination = aliases ? scratch : *output;

        while (current_count > 1) {
            const unsigned int blocks =
                blocks_for(current_count, threads_per_block);
            reduce_kernel<<<blocks, threads_per_block,
                            static_cast<size_t>(threads_per_block) *
                                sizeof(float)>>>(
                current, destination, current_count);
            check_cuda(cudaGetLastError(), "reduce_kernel launch");

            current = destination;
            current_count = blocks;
            if (current_count > 1) {
                destination = (current == *output) ? scratch : *output;
            }
        }

        if (current != *input) {
            check_cuda(cudaMemcpyAsync(*input, current, sizeof(float),
                                       cudaMemcpyDeviceToDevice),
                       "cudaMemcpyAsync");
        }

        if (scratch != nullptr) {
            check_cuda(cudaFree(scratch), "cudaFree");
            scratch = nullptr;
        }
        check_cuda(cudaDeviceSynchronize(), "cudaDeviceSynchronize");
    } catch (...) {
        if (scratch != nullptr) {
            cudaFree(scratch);
        }
        throw;
    }
}
