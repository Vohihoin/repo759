#include "stencil.cuh"
#include <cstdio>

__global__ void stencil_kernel(const float* image, const float* mask, float* output, unsigned int n, unsigned int R){

    std::size_t threads_per_block = blockDim.x;
    std::size_t localIdx = threadIdx.x;
    std::size_t globalIdx = blockIdx.x * blockDim.x + localIdx;
    
    extern __shared__ float shared_memory[];

    float* image_elements_needed = shared_memory;
    float* local_mask = shared_memory + (threads_per_block + 2*R);
    float* output_array = local_mask + (2*R + 1);

    // LOAD IMAGE ELEMENTS INTO SHARED MEMORY
    
    // Using assumption that threads_per_block >= 2 * R + 1
    // This means that we need only two rounds of loading to load all the required image elements into shared memory

    int image_start_index = blockIdx.x * blockDim.x - R;
    std::size_t num_image_elements_needed = threads_per_block + 2*R;
    
    image_elements_needed[localIdx] = (image_start_index + static_cast<int>(localIdx) < 0 || image_start_index + static_cast<int>(localIdx) >= n) ? 1.0f : image[image_start_index + static_cast<int>(localIdx)];
    if (localIdx + threads_per_block < num_image_elements_needed) {
        image_elements_needed[localIdx + threads_per_block] = (image_start_index + static_cast<int>(localIdx) + static_cast<int>(threads_per_block) < 0 || image_start_index + static_cast<int>(localIdx) + static_cast<int>(threads_per_block) >= n) ? 1.0f : image[image_start_index + static_cast<int>(localIdx) + threads_per_block];
    }
    
    __syncthreads();
    
    // LOAD MASK INTO SHARED MEMORY

    // Using assumption that threads_per_block >= 2 * R + 1
    // This ensures that we have enough threads to load the mask into shared memory
    
    // Load in the mask to shared memory
    if (localIdx < 2 * R + 1) {
        local_mask[localIdx] = mask[localIdx];
    }

    __syncthreads();

    // Perform the stencil computation for the current thread's output element
    output_array[localIdx] = 0.0f;
    for (std::size_t i = 0; i < 2 * R + 1; i++){
        output_array[localIdx] += local_mask[i] * image_elements_needed[localIdx + i];
    }

    if (globalIdx < n){
        output[globalIdx] = output_array[localIdx];
    }
    
}

__host__ void stencil(const float* image,
                      const float* mask,
                      float* output,
                      unsigned int n,
                      unsigned int R,
                      unsigned int threads_per_block){
    
    // The following parameters are per block with <threads_per_block> threads per block
    std::size_t image_elements_needed = threads_per_block + 2*R;
    std::size_t mask_elements_needed = 2*R + 1;
    std::size_t num_output_elements = threads_per_block;

    // We will partition the shared memory into
    // image_elements_needed, mask_elements_needed and output elements
    std::size_t total_shared_memory_needed = (image_elements_needed + mask_elements_needed + num_output_elements) * sizeof(float);

    std::size_t numBlocks = (n + threads_per_block - 1) / threads_per_block;

    stencil_kernel<<<numBlocks, threads_per_block, total_shared_memory_needed>>>(image, mask, output, n, R);

    cudaError_t err = cudaGetLastError();
    if (err != cudaSuccess)
        fprintf(stderr, "Launch failed: %s\n", cudaGetErrorString(err));
    err = cudaDeviceSynchronize();
    if (err != cudaSuccess)
        fprintf(stderr, "Kernel failed: %s\n", cudaGetErrorString(err));

}