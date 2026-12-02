#include <bits/stdc++.h>
#include <thrust/device_vector.h>
#include <thrust/host_vector.h>

#define INF -1

__global__ void bfs_layer_kernel(
        int n,
        const int* vertices,
        const int* edges,
        int* dist,
        int layer,
        bool* changed
) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (idx >= n) return;

    if (dist[idx] == layer) {
        for (int ptr = vertices[idx]; ptr < vertices[idx + 1]; ptr++) {
            int destination = edges[ptr];
            if (dist[destination] == INF) {
                dist[destination] = layer + 1;
                *changed = true;
            }
        }
    }
}

int main() {
    std::cin.tie(0);
    std::ios_base::sync_with_stdio(false);
    std::vector<std::pair<int, int>> edges;
    edges.reserve(200000);
    std::string line;
    int n;
    int a, b;
    while (std::cin.peek() == '#')
    {
        std::getline(std::cin, line);
    }

    while(std::cin >> a >> b) {
        if (a == b) continue;
        if(a > b) std::swap(a, b);
        n = std::max(n, b);
        edges.emplace_back(a, b);
    }
    n++;

    std::vector<int> degrees(n, 0);

    for (auto [u, v] : edges) {
        degrees[u]++;
        degrees[v]++;
    }

    std::vector<int> vertices_sparse(n + 1, 0);
    for (int i = 0; i < n; i++)
        vertices_sparse[i + 1] = vertices_sparse[i] + degrees[i];

    std::vector<int> edges_sparse(2 * edges.size());

    thrust::device_vector<int> dev_vertices_sparse = vertices_sparse;

    for (auto [u, v] : edges) {
        edges_sparse[vertices_sparse[u]++] = v;
        edges_sparse[vertices_sparse[v]++] = u;
    }

    thrust::device_vector<int> dev_edges_sparse = edges_sparse;
    thrust::device_vector<int> dev_distances(n);
    thrust::device_vector<bool> dev_changed(1);

    int BLOCK = 256;
    int GRID = (n + BLOCK - 1) / BLOCK;

    auto vertices_sparse_pointer = thrust::raw_pointer_cast(dev_vertices_sparse.data());
    auto edges_sparse_pointer = thrust::raw_pointer_cast(dev_edges_sparse.data());
    auto distances_pointer = thrust::raw_pointer_cast(dev_distances.data());
    auto changed_pointer = thrust::raw_pointer_cast(dev_changed.data());
    for (int src = 0; src < n; src += 2019) {
        thrust::fill(dev_distances.begin(), dev_distances.end(), INF);
        dev_distances[src] = 0;
        int layer = 0;
        while (true) {
            dev_changed[0] = false;

            bfs_layer_kernel<<<GRID, BLOCK>>>(
                    n,
                    vertices_sparse_pointer,
                    edges_sparse_pointer,
                    distances_pointer,
                    layer,
                    changed_pointer
            );

            cudaDeviceSynchronize();
            if (!dev_changed[0]) break;
            layer++;
        }

        int local_max = thrust::reduce(
                dev_distances.begin(), dev_distances.end(),
                0,
                thrust::maximum<int>()
        );

        std::cout << local_max << "\n";
    }


    return 0;
}
