#include <stencil.cuh>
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

    for (int i = 0; i < 2*R + 1; i++) {
        mask[i] = distribution(generator);
    }
}