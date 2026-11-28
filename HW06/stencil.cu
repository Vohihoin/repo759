#include "stencil.cuh"

__global__ void stencil_kernel(const float* image, const float* mask, float* output, unsigned int n, unsigned int R){

}

__host__ void stencil(const float* image,
                      const float* mask,
                      float* output,
                      unsigned int n,
                      unsigned int R,
                      unsigned int threads_per_block){
    
    // The following parameters are per block with <threads_per_block> threads per block
    std::size_t image_elements_needed;
    std::size_t mask_elements_needed = 2*R + 1;
    std::size_t num_output_elements = threads_per_block;

    std::size_t total_shared_memory_needed = image_elements_needed + mask_elements_needed + num_output_elements;

}