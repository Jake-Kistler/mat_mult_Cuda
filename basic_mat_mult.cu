#include <iostream>
#include <fstream>
#include <random>
#include <chrono>
#include <cuda_runtime.h>

//  Constants 
const int SIZE_A = 25;
const int SIZE_B = 50;
const int SIZE_C = 100;
const int SIZE_D = 250;
const int SIZE_E = 500;
const int SIZE_F = 1000;
const int SIZE_G = 10000;
const int SIZE_H = 100000;
const int SIZE_I = 1000000;

//  Helper: Fill arrays with random floats 
void fill_random(float* arr, int size)
{
    std::mt19937 rng(123); // fixed seed for reproducibility
    std::uniform_real_distribution<float> dist(0.0f, 1.0f);
    for (int i = 0; i < size; i++)
        arr[i] = dist(rng);
}

//  CPU multiplication (baseline) 
float multiply_cpu(const float* A, const float* B, float* C, int N)
{
    auto start = std::chrono::high_resolution_clock::now();

    for (int i = 0; i < N; i++)
        C[i] = A[i] * B[i];

    auto end = std::chrono::high_resolution_clock::now();
    std::chrono::duration<float, std::milli> duration = end - start;

    return duration.count(); // return time in milliseconds
}

//  GPU kernel 
__global__ void multiply(float* A, float* B, float* C, int N)
{
    int i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i < N)
        C[i] = A[i] * B[i];
}

//  Main program 
int main()
{
    const int sizes[] = { SIZE_A, SIZE_B, SIZE_C, SIZE_D,
                          SIZE_E, SIZE_F, SIZE_G, SIZE_H, SIZE_I };

    std::ofstream csv("results.csv");
    csv << "Size,CPU(ms),GPU(ms)\n";

    for (int N : sizes)
    {
        //  Host allocations 
        float *h_A = new float[N];
        float *h_B = new float[N];
        float *h_C = new float[N];

        fill_random(h_A, N);
        fill_random(h_B, N);

        //  Device allocations 
        float *d_A, *d_B, *d_C;
        cudaMalloc(&d_A, N * sizeof(float));
        cudaMalloc(&d_B, N * sizeof(float));
        cudaMalloc(&d_C, N * sizeof(float));

        //  CPU version 
        float cpu_time = multiply_cpu(h_A, h_B, h_C, N);

        //  Copy to GPU 
        cudaMemcpy(d_A, h_A, N * sizeof(float), cudaMemcpyHostToDevice);
        cudaMemcpy(d_B, h_B, N * sizeof(float), cudaMemcpyHostToDevice);

        //  Launch kernel 
        int threads = 256; // number of threads per block
        int blocks = (N + threads - 1) / threads; // enough blocks to cover N

        cudaEvent_t start, stop;
        cudaEventCreate(&start);
        cudaEventCreate(&stop);

        cudaEventRecord(start);
        multiply<<<blocks, threads>>>(d_A, d_B, d_C, N);
        cudaEventRecord(stop);
        cudaEventSynchronize(stop);

        float gpu_time = 0;
        cudaEventElapsedTime(&gpu_time, start, stop);

        //  Output 
        csv << N << "," << cpu_time << "," << gpu_time << "\n";

        //  Cleanup 
        cudaFree(d_A);
        cudaFree(d_B);
        cudaFree(d_C);
        delete[] h_A;
        delete[] h_B;
        delete[] h_C;
    }

    csv.close();
    std::cout << "Results written to results.csv" << std::endl;

    return 0;
}
