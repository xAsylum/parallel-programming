#include <iostream>
#include <vector>
#include <cmath>

int n;
short* weights;
int* distances;

const int INF = 1e6;

bool relax(int v, int u) {
    int weight = weights[v*n + u];
    if(distances[v] + weight < distances[u]) {
        distances[u] = distances[v] + weight;
        return true;
    }
    return false;
}


bool bellman_ford() {
    for (int i = 0; i < n; i++) distances[i] = INF;
    distances[0] = 0;
    int iter = 0;
    while(true) {
        if(iter > n) return false;
        bool relaxed = false;
        for (int v = 0; v < n; v++) {
            for (int u = 0; u < n; u++) {
                if(u == v) continue;
                if(relax(v, u)) relaxed = true;
            }
        }
        //if(!relaxed) return true;
        iter++;
    }
}

void solve_case() {
    std::cin >> n;
    distances = new int[n];
    weights = new short[n*n];
    for(int v = 0; v < n; v++) {
        for(int u = 0; u < n; u++) {
            short x; std::cin >> x;
            weights[n*v + u] = x;
        }
    }
    if(bellman_ford())
    for (int i = 0; i < n; i++)
        std::cout << distances[i] << " \n"[i==n-1];
    else std::cout << "NIE\n";
}

int main() {
    std::cin.tie(0);
    std::cout.tie(0);
    std::ios_base::sync_with_stdio(false);
    solve_case();
    return 0;
}