#include <matmul.cuh>
#include <iostream>

int main(int argc, char** argv){

    if (argc < 3){
        std::cout << "Usage: " << argv[0] << " <n> <threads_per_block>" << std::endl;
    }

    std::size_t n = atoi(argv[1]);
    unsigned int threads_per_block = atoi(argv[2]);

    float* hA = new float[n*n];
    float* hB = new float[n*n];
    float* hC = new float[n*n];

    // Fill the arrays with random values


    // Transfer the arrays over to be device arrays
    float *dA, *dB, *dC;

    cudaError_t err = cudaMalloc(&dA, n*n);
    if (err != cudaSuccess)
    {
        std::cout << "Error allocating memory: " << cudaGetErrorString(err) << std::endl;
        return 1;
    }

    err = cudaMalloc(&dB, n*n);
    if (err != cudaSuccess)
    {
        std::cout << "Error allocating memory: " << cudaGetErrorString(err) << std::endl;
        return 1;
    }

    err = cudaMalloc(&dC, n*n);
    if (err != cudaSuccess)
    {
        std::cout << "Error allocating memory: " << cudaGetErrorString(err) << std::endl;
        return 1;
    }


    matmul(dA, dB, dC, n, threads_per_block);

    delete[] hA;
    delete[] hB;
    delete[] hC;
}