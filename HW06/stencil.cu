#include "stencil.cuh"

__global__ void stencil_kernel(const float* image, const float* mask, float* output, unsigned int n, unsigned int R){

    std::size_t threads_per_block = blockDim.x;

    extern __shared__ float shared_memory[];

    float* image_elements_needed = shared_memory;
    float* local_mask = shared_memory + (threads_per_block + 2*R);


    // Using assumption that threads_per_block >= 2 * R + 1
    // This ensures that we have enough threads to load the mask into shared memory
    std::size_t localIdx = threadIdx.x;
    std::size_t globalIdx = blockIdx.x * blockDim.x + localIdx;

    // Load in the mask to shared memory
    if (localIdx < 2 * R + 1) {
        local_mask[localIdx] = mask[localIdx];
    }

    // Using assumption that threads_per_block >= 2 * R + 1
    // This means that we need only two rounds of loading to load
    // image_element_needed = threads_per_block + 2*R elements

    std::size_t image_start_index = blockIdx.x * blockDim.x - R;
    std::size_t num_image_elements_needed = threads_per_block + 2*R;
    std::size_t image_end_index = image_start_index + num_image_elements_needed - 1;

    for (std::size_t i = 0; i < num_image_elements_needed; i++){
        image_elements_needed[i] = image[image_start_index + i];
    }

    __syncthreads();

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
    std::size_t total_shared_memory_needed = image_elements_needed + mask_elements_needed + num_output_elements;

    std::size_t numBlocks = (n + threads_per_block - 1) / threads_per_block;

    stencil_kernel<<<numBlocks, threads_per_block, total_shared_memory_needed>>>(image, mask, output, n, R);

}