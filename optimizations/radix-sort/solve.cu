#include <bits/stdc++.h>
#include <thrust/transform.h>
#include <thrust/functional.h>
#include <thrust/execution_policy.h>

const short bytes_count = 32;

__global__ void counting_sort(int n, int* a, int* v,
                              int* tmp, int bit, int zeros) {
    int mask = 1 << (bit - 1);
    int tid = blockIdx.x * blockDim.x + threadIdx.x;
    if (tid >= n) return;
    int on = (a[tid] & mask) >> (bit - 1);
    if (on == 0) {
        tmp[tid - v[tid]] = a[tid];
    } else {
        int idx = zeros + (v[tid] - 1);
        tmp[idx] = a[tid];
    }
}

void gpusort(int n, int* a) {
    int* v, *tmp;
    cudaMalloc(&v, n*sizeof(int));
    cudaMalloc(&tmp, n*sizeof(int));
    for (int i = 1 ; i <= bytes_count; i++) {
        int mask = 1 << (i - 1);
        cudaMemcpy(v, a, n * sizeof(int), cudaMemcpyDeviceToDevice);
        thrust::transform(thrust::device, a, a + n, v, [=] __device__(int number) -> int {
            return (number & mask) >> (i - 1);
        });
        thrust::inclusive_scan(thrust::device, v, v + n, v);
        cudaDeviceSynchronize();
        int ones_count;
        cudaMemcpy(&ones_count, &v[n - 1], sizeof(int), cudaMemcpyDeviceToHost);
        int zeros_count = n - ones_count;
        const int BLOCK = 256;
        const int GRID = (n + BLOCK - 1) / BLOCK;
        counting_sort<<<GRID, BLOCK>>>(n, a, v, tmp, i, zeros_count);
        cudaMemcpy(a, tmp, n * sizeof(int), cudaMemcpyDeviceToDevice);
    }
    cudaFree(v);
    cudaFree(tmp);
}
/*
void solve_case_gpu() {
    int n; std::cin >> n;
    auto* A = new int [n];
    for (int i = 0; i < n; i++) std::cin >> A[i];
    int *A_dev;
    cudaMalloc(&A_dev, n*sizeof(int64_t));
    cudaMemcpy((void*)A_dev, (void*)A, n * sizeof(int), cudaMemcpyHostToDevice);
    gpusort(n, A_dev);
    cudaDeviceSynchronize();
    cudaMemcpy((void*)A, (void*)A_dev, n * sizeof(int), cudaMemcpyDeviceToHost);
    cudaDeviceSynchronize();
    for (int i = 0; i < n; i++) std::cout << A[i] << " \n"[i==n-1];

    delete[] A;
}

int main() {
    std::cin.tie(0);
    std::ios_base::sync_with_stdio(false);
    solve_case_gpu();
}*/