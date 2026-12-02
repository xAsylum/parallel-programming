#include <bits/stdc++.h>
#include <thrust/scan.h>
#include <thrust/sort.h>
#include <thrust/reduce.h>
#include <thrust/device_ptr.h>
#include <thrust/unique.h>
#include "moderngpu/transform.hxx"
#include "moderngpu/kernel_reduce.hxx"

#define ll long long

int main() {
    std::cin.tie(0);
    std::ios_base::sync_with_stdio(false);

    std::vector<std::pair<int, int>> undirected_edges;
    undirected_edges.reserve(200000);
    std::string line;
    int n, m;
    int a, b;

    int *dev_e, *dev_v_sp, *dev_e_sp;
    ll *dev_ans;

    while (std::cin.peek() == '#') {
        std::getline(std::cin, line);
    }

    while(std::cin >> a >> b) {
        if (a == b) continue;
        if(a > b) std::swap(a, b);
        n = std::max(n, b);
        undirected_edges.emplace_back(a, b);
        undirected_edges.emplace_back(b, a);
    }
    n++;
    if (undirected_edges.empty()) {
        std::cout << "0\n";
        return 0;
    }

    thrust::sort(undirected_edges.begin(), undirected_edges.end());
    undirected_edges.erase(std::unique(undirected_edges.begin(), undirected_edges.end()), undirected_edges.end());

    std::vector<int> degrees(n, 0);
    int M = undirected_edges.size();

    for (size_t i = 0; i < M; i++) {
        if (i == 0 || undirected_edges[i] != undirected_edges[i - 1]) {
            degrees[undirected_edges[i].first]++;
        }
    }

    std::vector<std::pair<int, int>> oriented;
    oriented.reserve(M / 2);

    for (size_t i = 0; i < M; i++) {
        if (i > 0 && undirected_edges[i] == undirected_edges[i - 1])
            continue;

        auto [u, v] = undirected_edges[i];

        if (degrees[u] < degrees[v] ||
            (degrees[u] == degrees[v] && u < v)) {
            oriented.emplace_back(u, v);
        }
    }

    undirected_edges.clear();
    undirected_edges.shrink_to_fit();

    m = oriented.size();

    std::vector<int> vertices_sparse(n + 1, 0);
    std::vector<int> edges_sparse(m);

    for (auto [u, v] : oriented) {
        vertices_sparse[u + 1]++;
    }

    thrust::inclusive_scan(vertices_sparse.begin(), vertices_sparse.end(), vertices_sparse.begin());

    cudaMalloc(&dev_v_sp, (n + 1) * sizeof(int));
    cudaMemcpy(dev_v_sp, vertices_sparse.data(), (n + 1) * sizeof(int), cudaMemcpyHostToDevice);


    for (auto [u, v] : oriented) {
        edges_sparse[vertices_sparse[u]++] = v;
    }

    vertices_sparse.clear();
    vertices_sparse.shrink_to_fit();

    cudaMalloc(&dev_e_sp, m * sizeof(int));
    cudaMemcpy(dev_e_sp, edges_sparse.data(), m * sizeof(int), cudaMemcpyHostToDevice);

    edges_sparse.clear();
    edges_sparse.shrink_to_fit();

    std::vector<int> edge_array(2 * m);

#pragma omp parallel for if (m > 10000)
    for (int i = 0; i < m; i++) {
        edge_array[2 * i] = oriented[i].first;
        edge_array[2 * i + 1] = oriented[i].second;
    }


    oriented.clear();
    oriented.shrink_to_fit();

    cudaMalloc(&dev_e, 2 * m * sizeof(int));
    cudaMalloc(&dev_ans, m * sizeof(ll));

    cudaMemcpy(dev_e, edge_array.data(), 2 * m * sizeof(int), cudaMemcpyHostToDevice);


    edge_array.clear();
    edge_array.shrink_to_fit();

    mgpu::standard_context_t context(false);

    mgpu::transform([=] MGPU_DEVICE(int index) {
        int x = dev_e[2 * index];
        int y = dev_e[2 * index + 1];
        dev_ans[index] = 0;
        int i = dev_v_sp[x];
        int j = dev_v_sp[y];
        int ea = dev_v_sp[x + 1];
        int eb = dev_v_sp[y + 1];

        int ans = 0;
        while (i < ea && j < eb) {
            int na = dev_e_sp[i];
            int nb = dev_e_sp[j];
            if (na == nb) {
                i++;
                j++;
                ans++;
            } else if (na < nb) {
                i++;
            } else j++;
        }
        dev_ans[index] = (ll)ans;
    }, m, context);

    cudaDeviceSynchronize();

    ll* sum_dev = nullptr;
    cudaMalloc(&sum_dev, sizeof(ll));

    ll sum;

    mgpu::reduce(
            dev_ans,
            m,
            sum_dev,
            mgpu::plus_t<ll>(),
            context
    );

    cudaMemcpy(&sum, sum_dev, sizeof(ll), cudaMemcpyDeviceToHost);


    cudaFree(dev_e);
    cudaFree(dev_v_sp);
    cudaFree(dev_e_sp);
    cudaFree(dev_ans);

    std::cout << sum << "\n";

    return 0;
}