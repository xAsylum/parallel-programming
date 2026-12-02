#include <bits/stdc++.h>

__global__ void sweep_up(int n, int64_t* S) {
    const int block_size = blockDim.x;
    long local = threadIdx.x;
    long base = blockIdx.x * block_size;
    long tid = base + local;
    if (tid >= n) return;
    for (int offset = 1; offset < block_size; offset <<= 1) {
        __syncthreads();
        int64_t a = S[tid], b = 0;
        long src = local - offset;
        if (src >= 0 && base + src < n) b = S[base + src];
        __syncthreads();
        S[tid] = a + b;
    }
}

__global__ void block_last_elements(int n, int64_t* S, int64_t* B) {
    int block_size = blockDim.x;
    int block_id = blockIdx.x;
    long idx = block_id * block_size + (block_size - 1);
    if (idx >= n) idx = n - 1;
    B[block_id] = S[idx];
}


__global__ void add_offsets(int n, int64_t* S, int64_t* offsets) {
    if (blockIdx.x == 0) return;
    long idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (idx >= n) return;
    S[idx] += offsets[blockIdx.x - 1];
}


void prefixsum(int n, int64_t* A, int64_t* S) {
    cudaMemcpy((void *) S, (void *) A, n * sizeof(int64_t), cudaMemcpyDeviceToDevice);
    const int block_size = 1024;
    int num_blocks = (n + block_size - 1) / block_size;
    int64_t *B = new int64_t[num_blocks], *B_dev;

    sweep_up<<<num_blocks, block_size>>>(n, S);
    cudaDeviceSynchronize();
    cudaMalloc(&B_dev, num_blocks * sizeof(int64_t));

    block_last_elements<<<num_blocks, block_size>>>(n, S, B_dev);
    cudaDeviceSynchronize();

    cudaMemcpy(B, B_dev, num_blocks * sizeof(int64_t), cudaMemcpyDeviceToHost);

    for (int i = 1; i < num_blocks; i++) B[i] += B[i - 1];

    cudaMemcpy(B_dev, B, num_blocks * sizeof(int64_t), cudaMemcpyHostToDevice);
    add_offsets<<<num_blocks, block_size>>>(n, S, B_dev);
    cudaDeviceSynchronize();
    cudaFree(B_dev);
    delete[] B;
}
/*
void solve_case_gpu() {
    int n; std::cin >> n;
    auto* A = new int64_t [n];
    auto* S = new int64_t [n];
    for (int i = 0; i < n; i++) std::cin >> A[i];
    int64_t *A_dev, *S_dev;
    cudaMalloc(&A_dev, n*sizeof(int64_t));
    cudaMalloc(&S_dev, n*sizeof(int64_t));
    cudaMemcpy((void*)A_dev, (void*)A, n * sizeof(int64_t), cudaMemcpyHostToDevice);
    cudaMemcpy((void*)S_dev, (void*)S, n * sizeof(int64_t), cudaMemcpyHostToDevice);
    prefixsum(n, A_dev, S_dev);
    cudaMemcpy((void*)S, (void*)S_dev, n * sizeof(int64_t), cudaMemcpyDeviceToHost);
    for (int i = 0; i < n; i++) std::cout << S[i] << " \n"[i==n-1];
    delete[] A;
    delete[] S;
}

int main() {
    std::cin.tie(0);
    std::ios_base::sync_with_stdio(false);
    solve_case_gpu();
}*/
