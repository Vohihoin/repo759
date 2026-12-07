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
    
    int row = by * block_dim + ty;
    int col = bx * block_dim + tx;
    int final_index = N * row + col;

    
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
        
        __syncthreads();
        
        for (int k = 0; k < block_dim; ++k) {
            Csub += As[ty*block_dim + k] * Bs[k*block_dim + tx];
        }
        
        __syncthreads();
    }
    
    if (row < N && col < N) { // Ensure we don't write out of bounds
        C[final_index] = Csub;
    }

}

__global__ void matmul_kernel_2(const float* A, const float* B, float* C, int N, unsigned int block_dim) {
    
    int bx = blockIdx.x; 
    int by = blockIdx.y;
    
    int tx = threadIdx.x;
    int ty = threadIdx.y;
    
    int row = by * block_dim + ty;
    int col = bx * block_dim + tx;
    int final_index = N * row + col;
    
    int aBegin = N * block_dim * by;
    int aEnd = aBegin + N - 1;
        
    int aStep = block_dim;
        
    int bBegin = block_dim * bx;
    int bStep = N * block_dim;
        
    float Csub = 0;
        
    extern __shared__ char tiles[];
    
    float* As = reinterpret_cast<float*>(tiles);
    float* Bs = As + (block_dim * block_dim);
        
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
            
        __syncthreads();
            
        for (int k = 0; k < block_dim; ++k) {
            Csub += As[ty*block_dim + k] * Bs[k*block_dim + tx];
        }
            
        __syncthreads();
    }

    if (row < N && col < N) {
        C[final_index] = Csub;
    }
}

__global__ void matmul_kernel_3(const double* A, const double* B, double* C, int N, unsigned int block_dim) {

    int bx = blockIdx.x; 
    int by = blockIdx.y;

    int tx = threadIdx.x;
    int ty = threadIdx.y;

    int row = by * block_dim + ty;
    int col = bx * block_dim + tx;
    int final_index = N * row + col;

    int aBegin = N * block_dim * by;
    int aEnd = aBegin + N - 1;
    
    int aStep = block_dim;
    
    int bBegin = block_dim * bx;
    int bStep = N * block_dim;
    
    double Csub = 0;
    
    extern __shared__ char tiles[];
        
    double* As = reinterpret_cast<double*>(tiles);
    double* Bs = As + (block_dim * block_dim);
    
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
        
        __syncthreads();
        
        for (int k = 0; k < block_dim; ++k) {
            Csub += As[ty*block_dim + k] * Bs[k*block_dim + tx];
        }
        
        __syncthreads();
    }
    
    if (row < N && col < N) {
        C[final_index] = Csub;
    }
}
