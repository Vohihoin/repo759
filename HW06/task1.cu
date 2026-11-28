#include <random>
#include <ratio>
#include <iomanip>
#include <cstdlib>
#include <iostream>

#include "matmul.cuh"


#define BASE_TEST

int main(int argc, char** argv){

    if (argc < 3){
        std::cout << "Usage: " << argv[0] << " <n> <threads_per_block>" << std::endl;
	return 1;
    }

    #ifdef BASE_TEST
    std::size_t n = 3;
    #else
    std::size_t n = atoi(argv[1]);
    #endif

    unsigned int threads_per_block = atoi(argv[2]);

    std::cout << "Number of elements = " << n << std::endl;
    std::cout << "Threads per block = " << threads_per_block << std::endl;

    float* hA = new float[n*n];
    float* hB = new float[n*n];
    float* hC = new float[n*n];

    // Fill the arrays with random values
    // create a random number generator
    std::random_device rd;
    std::mt19937 generator(rd()); // creates a Mersenne Twister random number generator

    // create a uniform real distribution between -1.0 and 1.0 for the 
    // matrix multiplication
    std::uniform_real_distribution<float> distribution(-1.0f, 1.0f);

    #ifdef BASE_TEST

    delete[] hA;
    hA = new float[n*n]{
        1, 2, 3,
        4, 5, 6,
        7, 8, 9,
    };

    // Print out the matrix hA for verification
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < n; j++) {
            std::cout << hA[i*n + j] << " ";
        }
        std::cout << std::endl;
    }

    delete[] hB;
    hB = new float[n*n]{
        1, 2, 3,
        4, 5, 6,
        7, 8, 9,
    };

    // Print out the matrix hB for verification
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < n; j++) {
            std::cout << hB[i*n + j] << " ";
        }
        std::cout << std::endl;
    }

    #else 

    for (int i = 0; i < n*n; i++) {
        hA[i] = distribution(generator);
    }

    for (int i = 0; i < n*n; i++) {
        hB[i] = distribution(generator);
    }

    #endif 

    // Transfer the arrays over to be device arrays
    float *dA, *dB, *dC;

    cudaError_t err = cudaMalloc(&dA, n*n*sizeof(float));
    if (err != cudaSuccess)
    {
        std::cout << "Error allocating memory: " << cudaGetErrorString(err) << std::endl;
        return 1;
    }

    err = cudaMalloc(&dB, n*n*sizeof(float));
    if (err != cudaSuccess)
    {
        std::cout << "Error allocating memory: " << cudaGetErrorString(err) << std::endl;
        return 1;
    }

    err = cudaMalloc(&dC, n*n*sizeof(float));
    if (err != cudaSuccess)
    {
        std::cout << "Error allocating memory: " << cudaGetErrorString(err) << std::endl;
        return 1;
    }

    cudaMemcpy(dA, hA, ((n*n) * sizeof(float)), cudaMemcpyHostToDevice);
    cudaMemcpy(dB, hB, ((n*n) * sizeof(float)), cudaMemcpyHostToDevice);

    // create the cuda events for timing
    cudaEvent_t start;
    cudaEvent_t stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    cudaEventRecord(start);

    // Launch the kernel through matmul function
    matmul(dA, dB, dC, n, threads_per_block);
    
    cudaEventRecord(stop);
    
    // Wait for the kernel to synchronize
    cudaEventSynchronize(stop);

    // Get the elapsed time in milliseconds
    float ms;
    cudaEventElapsedTime(&ms, start, stop);

    cudaMemcpy(hC, dC, ((n*n) * sizeof(float)), cudaMemcpyDeviceToHost);

    // Print out all elements of the resulting matrix hC as a 2D matrix
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < n; j++) {
            std::cout << hC[i*n + j] << " ";
        }
        std::cout << std::endl;
    }

    // Print out the last element of the array and the time it took to run the kernel
    std::cout << hC[n*n-1] << std::endl;
    std::cout << ms << std::endl; 

    delete[] hA;
    delete[] hB;
    delete[] hC;

    cudaFree(dA);
    cudaFree(dB);
    cudaFree(dC);
}
