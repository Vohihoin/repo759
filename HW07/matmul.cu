#include "matmul.cuh"

__global__ void matmul_kernel_1(const int* A, const int* B, int* C, int N, unsigned int block_dim);
__global__ void matmul_kernel_2(const float* A, const float* B, float* C, int N, unsigned int block_dim);
__global__ void matmul_kernel_3(const double* A, const double* B, double* C, int N, unsigned int block_dim);

/**
 * @brief Host function to perform matrix multiplication for int type
 */
__host__ void matmul_1(const int *A, const int *B, int *C, unsigned int n, unsigned int block_dim){
    dim3 dimBlock(block_dim, block_dim);
    dim3 dimGrid((n + block_dim - 1) / block_dim, (n + block_dim - 1) / block_dim);

    size_t sharedMemSize = 2 * block_dim * block_dim * sizeof(int); // Shared memory size for both A and B tiles

    matmul_kernel_1<<<dimGrid, dimBlock, sharedMemSize>>>(A, B, C, n, block_dim);
}

/**
 * @brief Host function to perform matrix multiplication for float type
 */
__host__ void matmul_2(const float *A, const float *B, float *C, unsigned int n, unsigned int block_dim){
    dim3 dimBlock(block_dim, block_dim);
    dim3 dimGrid((n + block_dim - 1) / block_dim, (n + block_dim - 1) / block_dim);

    size_t sharedMemSize = 2 * block_dim * block_dim * sizeof(float); // Shared memory size for both A and B tiles

    matmul_kernel_2<<<dimGrid, dimBlock, sharedMemSize>>>(A, B, C, n, block_dim);
}

/**
 * @brief Host function to perform matrix multiplication for double type
 */
__host__ void matmul_3(const double *A, const double *B, double *C, unsigned int n, unsigned int block_dim){
    dim3 dimBlock(block_dim, block_dim);
    dim3 dimGrid((n + block_dim - 1) / block_dim, (n + block_dim - 1) / block_dim);

    size_t sharedMemSize = 2 * block_dim * block_dim * sizeof(double); // Shared memory size for both A and B tiles

    matmul_kernel_3<<<dimGrid, dimBlock, sharedMemSize>>>(A, B, C, n, block_dim);
}


__global__ void matmul_kernel_1(const int* A, const int* B, int* C, int N, unsigned int block_dim) {
    
    int bx = blockIdx.x; 
    int by = blockIdx.y;
    
    int tx = threadIdx.x;
    int ty = threadIdx.y;
    
    int final_index = N * (by * block_dim + ty) + (bx * block_dim + tx);

    if (!(final_index > N * N - 1)) {
        
        int aBegin = N * block_dim * by;
        int aEnd = aBegin + N - 1;
        
        int aStep = block_dim;
        
        int bBegin = block_dim * bx;
        int bStep = N * block_dim;
        
        int Csub = 0;

        extern __shared__ char tiles[];
        
        int* As = reinterpret_cast<int*>(tiles);
        int* Bs = As + (block_dim * block_dim); // Offset for B tile in shared memory
        
        for (int a = aBegin, b = bBegin; a <= aEnd; a += aStep, b += bStep) {
            
            if ((a % N) + tx < N && (a / N) + ty < N) {
                As[ty*block_dim + tx] = A[a + N * ty + tx];
            } else {
                As[ty*block_dim + tx] = 0;
            }
            
            if ((b % N) + tx < N && (b / N) + ty < N) {
                Bs[ty*block_dim + tx] = B[b + N * ty + tx];
            } else {
                Bs[ty*block_dim + tx] = 0;
            }

            As[ty*block_dim + tx] = A[a + N * ty + tx];
            Bs[ty*block_dim + tx] = B[b + N * ty + tx];
            
            __syncthreads();
            
            for (int k = 0; k < block_dim; ++k) {
                Csub += As[ty*block_dim + k] * Bs[k*block_dim + tx];
            }
            
            __syncthreads();
        }
        
        C[final_index] = Csub;
    }
}

__global__ void matmul_kernel_2(const float* A, const float* B, float* C, int N, unsigned int block_dim) {
    
    // The "tile indices" of the block in the grid
    int bx = blockIdx.x; 
    int by = blockIdx.y;
    
    // The "thread indices" of the thread in the block
    int tx = threadIdx.x;
    int ty = threadIdx.y;
    
    // The final index in the output matrix C for this thread
    int final_index = N * (by * block_dim + ty) + (bx * block_dim + tx);
    
    // First check, if the final index is out of bounds, we don't need to do any computations
    if (!(final_index > N * N - 1)) {
        
        int aBegin = N * block_dim * by; // Starting index of the tile in A
        int aEnd = aBegin + N - 1; // Ending index of the tile in A
        
        int aStep = block_dim; // Step size to move to the next tile in A
        
        int bBegin = block_dim * bx; // Starting index of the tile in B
        int bStep = N * block_dim;
        
        float Csub = 0; // Accumulator for the result of the tile multiplication
        
        extern __shared__ char tiles[];
    
        float* As = reinterpret_cast<float*>(tiles);
        float* Bs = As + (block_dim * block_dim); // Offset for B tile in shared memory
        
        
        for (int a = aBegin, b = bBegin; a <= aEnd; a += aStep, b += bStep) {
            
            // Load the tiles into shared memory
            
            // Bounds checking
            if ((a % N) + tx < N && (a / N) + ty < N) {
                As[ty*block_dim + tx] = A[a + N * ty + tx]; // Load tile from A
            } else {
                As[ty*block_dim + tx] = 0; // Out of bounds, set to 0
            }
            
            if ((b % N) + tx < N && (b / N) + ty < N) {
                Bs[ty*block_dim + tx] = B[b + N * ty + tx]; // Load tile from B
            } else {
                Bs[ty*block_dim + tx] = 0; // Out of bounds, set to 0
            }
            
            As[ty*block_dim + tx] = A[a + N * ty + tx]; // Load tile from A
            Bs[ty*block_dim + tx] = B[b + N * ty + tx]; // Load tile from B (same thread index within both tiles A and B)
            
            __syncthreads(); // Synchronize to ensure all threads have loaded their data
            
            for (int k = 0; k < block_dim; ++k) {
                Csub += As[ty*block_dim + k] * Bs[k*block_dim + tx]; // Perform the multiplication and accumulate
            }
            
            __syncthreads(); // Synchronize to ensure all threads have completed their computation before loading new tiles
            // Else we may have a race condition where one thread is loading in a new tile element before
            // another thread that needs that element for computation has finished
        }
        
        
        // Final index based on both tile and thread indices within the tile
        C[final_index] = Csub;
        
    }
}

__global__ void matmul_kernel_3(const double* A, const double* B, double* C, int N, unsigned int block_dim) {

    int bx = blockIdx.x; 
    int by = blockIdx.y;

    int tx = threadIdx.x;
    int ty = threadIdx.y;

    int final_index = N * (by * block_dim + ty) + (bx * block_dim + tx);

    if (!(final_index > N * N - 1)) {
    
        int aBegin = N * block_dim * by;
        int aEnd = aBegin + N - 1;
    
        int aStep = block_dim;
    
        int bBegin = block_dim * bx;
        int bStep = N * block_dim;
    
        double Csub = 0;
    
        extern __shared__ char tiles[];
        
        double* As = reinterpret_cast<double*>(tiles);
        double* Bs = As + (block_dim * block_dim); // Offset for B tile in shared memory
    
        for (int a = aBegin, b = bBegin; a <= aEnd; a += aStep, b += bStep) {
        
            if ((a % N) + tx < N && (a / N) + ty < N) {
                As[ty*block_dim + tx] = A[a + N * ty + tx];
            } else {
                As[ty*block_dim + tx] = 0;
            }
        
            if ((b % N) + tx < N && (b / N) + ty < N) {
                Bs[ty*block_dim + tx] = B[b + N * ty + tx];
            } else {
                Bs[ty*block_dim + tx] = 0;
            }

            As[ty*block_dim + tx] = A[a + N * ty + tx];
            Bs[ty*block_dim + tx] = B[b + N * ty + tx];
        
            __syncthreads();
        
            for (int k = 0; k < block_dim; ++k) {
                Csub += As[ty*block_dim + k] * Bs[k*block_dim + tx];
            }
        
            __syncthreads();
        }
    
        C[final_index] = Csub;
    }
}
