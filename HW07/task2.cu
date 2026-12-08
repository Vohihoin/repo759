#include "reduce.cuh"
#include <random>
#include <iostream>
#include <cstdlib>

int main(int argc, char** argv){

    if (argc < 3){
        std::cout << "Usage: " << argv[0] << " <n> <threads_per_block>" << std::endl;
	    return 1;
    }

    unsigned int n = atoi(argv[1]);
    unsigned int threads_per_block = atoi(argv[2]);

    float* h_input_array = new float[n];

    float* d_input_array;
    float* d_output_array;

    // Allocate memory on the device
    cudaError_t err;
    
    err = cudaMalloc((void**)&d_input_array, n * sizeof(float));
    if (err != cudaSuccess) {
        std::cerr << "Error allocating device memory for input array: " << cudaGetErrorString(err) << std::endl;
        return 1;
    }   

    const unsigned long long elements_per_block =
        2ULL * static_cast<unsigned long long>(threads_per_block);
    unsigned int output_array_size = static_cast<unsigned int>(
        (static_cast<unsigned long long>(n) + elements_per_block - 1) /
        elements_per_block);
    
    err = cudaMalloc((void**)&d_output_array, output_array_size * sizeof(float));
    if (err != cudaSuccess) {
        std::cerr << "Error allocating device memory for output array: " << cudaGetErrorString(err) << std::endl;
        return 1;
    }

    // Fill the arrays with random values
    // create a random number generator
    std::random_device rd;
    std::mt19937 generator(rd()); // creates a Mersenne Twister random number generator

    // create a uniform real distribution between -1.0 and 1.0 for the 
    // matrix multiplication
    std::uniform_real_distribution<float> distribution(-1.0f, 1.0f);

    for (unsigned int i = 0; i < n; i++) {
        h_input_array[i] = distribution(generator);
    }

    // Copy the input array to the device
    cudaMemcpy(d_input_array, h_input_array, n * sizeof(float), cudaMemcpyHostToDevice);

    // Call the reduce function which launches the kernel
    cudaEvent_t start;
    cudaEvent_t stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    cudaEventRecord(start);
    reduce(&d_input_array, &d_output_array, n, threads_per_block);
    cudaEventRecord(stop);

    // Wait for the event to complete
    cudaEventSynchronize(stop);

    float ms;
    cudaEventElapsedTime(&ms, start, stop);

    float result;
    cudaMemcpy(&result, d_input_array, sizeof(float), cudaMemcpyDeviceToHost);

    std::cout << result << std::endl;
    std::cout << ms << std::endl;

    // Free device memory
    cudaFree(d_input_array);
    cudaFree(d_output_array);

    delete[] h_input_array;
}
