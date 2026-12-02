#include <bits/stdc++.h>

__global__ void cuda_diag(const char* a, const char*b, int* d0, int* d1, int* d2, size_t n, size_t d, size_t count) {
    int* diags[3] = {d0, d1, d2};
    size_t k = blockIdx.x * blockDim.x + threadIdx.x;
    if (k >= count) return;
    size_t i = min(d, n - 1) - k;
    size_t j = d - i;
    size_t left, up, slant;
    if(i > 0) left = min(d - 1, n - 1) - (i - 1); // distance between upmost and the left one
    if(j > 0) up = min(d - 1, n - 1) - i;
    if(i > 0 and j > 0) slant = min(d - 2, n - 1) - (i - 1);
    if (a[i] == b[j]) {
        if(i > 0 and j > 0) diags[0][k] = diags[2][slant] + 1;
        else diags[0][k] = 1;
    } else {
        int v1 = 0, v2 = 0;
        if(i > 0) v2 = diags[1][left];
        if(j > 0) v1 = diags[1][up];
        diags[0][k] = max(v1, v2);
    }
}

void solve_case_gpu() {
    std::string a, b;
    std::cin >> a >> b;
    size_t n = a.length(), m = b.length();
    size_t length = std::min(n, m);
    char *a_kernel, *b_kernel;
    cudaMalloc((void**)&a_kernel, n * sizeof(char));
    cudaMalloc((void**)&b_kernel, m * sizeof(char));
    cudaMemcpy(a_kernel, a.data(), n * sizeof(char), cudaMemcpyHostToDevice);
    cudaMemcpy(b_kernel, b.data(), m * sizeof(char), cudaMemcpyHostToDevice);
    int *diags[3] = {};
    for (int i : {0, 1, 2}) {
        cudaMalloc((void**)&(diags[i]), length * sizeof(int));
        cudaMemset(diags[i], 0, length * sizeof(int));
    }
    size_t diag = n + m - 1;
    for (size_t d = 0; d < diag; d++) {
        size_t count = std::min({d + 1, n, m, diag - d});
        int threads = 1024;
        size_t blocks = (count + threads - 1) / threads;
        cuda_diag<<<blocks, threads>>>(a_kernel, b_kernel, diags[0], diags[1], diags[2], n, d, count);
        std::swap(diags[1], diags[2]);
        std::swap(diags[0], diags[1]);
    }

    int ans = 0;
    cudaMemcpy(&ans, diags[1] + 0, sizeof(int), cudaMemcpyDeviceToHost);
    std::cout << ans << "\n";

    cudaFree(a_kernel);
    cudaFree(b_kernel);
    for (int i : {0, 1, 2})
        cudaFree(diags[i]);
}

int main() {
    std::cin.tie(0);
    std::ios_base::sync_with_stdio(false);
    int n; std::cin>>n;
    while(n--) solve_case_gpu();
}