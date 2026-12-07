#include <random>
#include <cuda_runtime.h>
#include <cstddef>
#include <iostream>
#include <iomanip>

#include "matmul.cuh"

int main(int argc, char** argv) {

    if (argc < 3){
        std::cout << "Usage: " << argv[0] << " <n> <block_dim>" << std::endl;
	    return 1;
    }

    unsigned int n = atoi(argv[1]);
    unsigned int block_dim = atoi(argv[2]);

    int* A_int;
    int* B_int;
    int* C_int;

    float* A_float;
    float* B_float;
    float* C_float;

    double* A_double;
    double* B_double;
    double* C_double;

    cudaError_t err = cudaMallocManaged(&A_int, n*n*sizeof(int));
    if (err != cudaSuccess)
    {
        std::cout << "Error allocating memory: " << cudaGetErrorString(err) << std::endl;
        return 1;
    }

    err = cudaMallocManaged(&B_int, n*n*sizeof(int));
    if (err != cudaSuccess)
    {
        std::cout << "Error allocating memory: " << cudaGetErrorString(err) << std::endl;
        return 1;
    }

    err = cudaMallocManaged(&C_int, n*n*sizeof(int));
    if (err != cudaSuccess)
    {
        std::cout << "Error allocating memory: " << cudaGetErrorString(err) << std::endl;
        return 1;
    }

    err = cudaMallocManaged(&A_float, n*n*sizeof(float));
    if (err != cudaSuccess)
    {
        std::cout << "Error allocating memory: " << cudaGetErrorString(err) << std::endl;
        return 1;
    }

    err = cudaMallocManaged(&B_float, n*n*sizeof(float));
    if (err != cudaSuccess)
    {
        std::cout << "Error allocating memory: " << cudaGetErrorString(err) << std::endl;
        return 1;
    }

    err = cudaMallocManaged(&C_float, n*n*sizeof(float));
    if (err != cudaSuccess)
    {
        std::cout << "Error allocating memory: " << cudaGetErrorString(err) << std::endl;
        return 1;
    }

    err = cudaMallocManaged(&A_double, n*n*sizeof(double));
    if (err != cudaSuccess)
    {
        std::cout << "Error allocating memory: " << cudaGetErrorString(err) << std::endl;
        return 1;
    }

    err = cudaMallocManaged(&B_double, n*n*sizeof(double));
    if (err != cudaSuccess)
    {
        std::cout << "Error allocating memory: " << cudaGetErrorString(err) << std::endl;
        return 1;
    }

    err = cudaMallocManaged(&C_double, n*n*sizeof(double));
    if (err != cudaSuccess)
    {
        std::cout << "Error allocating memory: " << cudaGetErrorString(err) << std::endl;
        return 1;
    }

    // Fill the arrays with random values
    // create a random number generator
    std::random_device rd;
    std::mt19937 generator(rd()); // creates a Mersenne Twister random number generator


    // matrix multiplication
    std::uniform_int_distribution<int> distribution_int(-10, 10);
    std::uniform_real_distribution<float> distribution_float(-1.0f, 1.0f);
    std::uniform_real_distribution<double> distribution_double(-1.0, 1.0);

    for (std::size_t i = 0; i < n*n; i++) {
        A_int[i] = distribution_int(generator);
    }

    for (std::size_t i = 0; i < n*n; i++) {
        B_int[i] = distribution_int(generator);
    }

    for (std::size_t i = 0; i < n*n; i++) {
        A_float[i] = distribution_float(generator);
    }

    for (std::size_t i = 0; i < n*n; i++) {
        B_float[i] = distribution_float(generator);
    }

    for (std::size_t i = 0; i < n*n; i++) {
        A_double[i] = distribution_double(generator);
    }

    for (std::size_t i = 0; i < n*n; i++) {
        B_double[i] = distribution_double(generator);
    }

    // create the cuda events for timing
    cudaEvent_t start;
    cudaEvent_t stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    cudaEventRecord(start);
    // Launch the kernel through matmul1 function
    matmul_1(A_int, B_int, C_int, n, block_dim);
    cudaEventRecord(stop);
    
    // Wait for the kernel to synchronize
    cudaEventSynchronize(stop);

    // Get the elapsed time in milliseconds
    float ms;
    cudaEventElapsedTime(&ms, start, stop);

    // Print out the last element of the int array and the time it took to run the kernel
    std::cout << C_int[n*n-1] << std::endl;
    std::cout << ms << std::endl; 

    cudaEventRecord(start);
    // Launch the kernel through matmul1 function
    matmul_2(A_float, B_float, C_float, n, block_dim);
    cudaEventRecord(stop);
    
    // Wait for the kernel to synchronize
    cudaEventSynchronize(stop);

    // Get the elapsed time in milliseconds
    cudaEventElapsedTime(&ms, start, stop);

    // Print out the last element of the array and the time it took to run the kernel
    std::cout << C_float[n*n-1] << std::endl;
    std::cout << ms << std::endl; 

    cudaEventRecord(start);
    // Launch the kernel through matmul1 function
    matmul_3(A_double, B_double, C_double, n, block_dim);
    cudaEventRecord(stop);
    
    // Wait for the kernel to synchronize
    cudaEventSynchronize(stop);

    // Get the elapsed time in milliseconds
    cudaEventElapsedTime(&ms, start, stop);

    // Print out the last element of the array and the time it took to run the kernel
    std::cout << C_double[n*n-1] << std::endl;
    std::cout << ms << std::endl; 

    cudaFree(A_int);
    cudaFree(B_int);
    cudaFree(C_int);

    cudaFree(A_float);
    cudaFree(B_float);
    cudaFree(C_float);

    cudaFree(A_double);
    cudaFree(B_double);
    cudaFree(C_double);
}