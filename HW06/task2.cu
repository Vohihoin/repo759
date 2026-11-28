#include "stencil.cuh"
#include <random>
#include <iostream>
#include <cstdlib>

int main(int argc, char** argv){

    if (argc < 4){
        std::cout << "Usage: " << argv[0] << " <n> <R> <threads_per_block>" << std::endl;
	    return 1;
    }

    unsigned int n = atoi(argv[1]);
    unsigned int R = atoi(argv[2]);
    unsigned int threads_per_block = atoi(argv[3]);

    float* image = new float[n];
    float* output = new float[n];
    float* mask = new float[2*R + 1];

    // Fill the arrays with random values
    // create a random number generator
    std::random_device rd;
    std::mt19937 generator(rd()); // creates a Mersenne Twister random number generator

    // create a uniform real distribution between -1.0 and 1.0 for the 
    // matrix multiplication
    std::uniform_real_distribution<float> distribution(-1.0f, 1.0f);


    for (unsigned int i = 0; i < n; i++) {
        image[i] = distribution(generator);
    }

    for (unsigned int i = 0; i < 2*R + 1; i++) {
        mask[i] = distribution(generator);
    }

    float* d_image;
    float* d_output;
    float* d_mask;

    cudaMalloc(&d_image, n * sizeof(float));
    cudaMalloc(&d_output, n * sizeof(float));
    cudaMalloc(&d_mask, (2*R + 1) * sizeof(float));

    cudaMemcpy(d_image, image, n * sizeof(float), cudaMemcpyHostToDevice);
    cudaMemcpy(d_mask, mask, (2*R + 1) * sizeof(float), cudaMemcpyHostToDevice);


    // create the cuda events for timing
    cudaEvent_t start;
    cudaEvent_t stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    cudaEventRecord(start);

    // Launch the stencil kernel (assuming a 1D grid and block configuration)
    stencil(d_image, d_mask, d_output, n, R,threads_per_block);
    
    cudaEventRecord(stop);
    
    // Wait for the kernel to synchronize
    cudaEventSynchronize(stop);

    // Get the elapsed time in milliseconds
    float ms;
    cudaEventElapsedTime(&ms, start, stop);

    cudaMemcpy(output, d_output, n * sizeof(float), cudaMemcpyDeviceToHost);

    std::cout << output[n-1] << std::endl;
    std::cout << ms << std::endl;


    cudaFree(d_image);
    cudaFree(d_output);
    cudaFree(d_mask);

    delete[] image;
    delete[] output;
    delete[] mask;

    return 0;
}