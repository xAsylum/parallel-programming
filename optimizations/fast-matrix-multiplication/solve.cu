#include <bits/stdc++.h>
 
#define split 16
 
__global__ void matmulpoint(int n, const float*a, const float*b, float* c) {
    int dy = threadIdx.x + blockIdx.x * blockDim.x;
    int dx = threadIdx.y + blockIdx.y * blockDim.y;
    if (dx >= n) return;
    if (dy >= n) return;
    float sum = 0.0f;
    for (int k = 0; k < n; k++) {
        sum += a[dx * n + k] * b[k * n + dy];
    }
    c[dx * n + dy] = sum;
}
 
void matmul(int n, float*a, float*b, float*c) {
    dim3 gridT ((split + n - 1) / split, (split + n - 1) / split);
    dim3 blockT(split, split);
    matmulpoint <<<gridT, blockT>>>(n, a, b, c);
    cudaDeviceSynchronize();
}
