#include <iostream>
#include <vector>
#include <map>
#include <iomanip>
#include <set>
#include <cmath>

struct edge_t {
    int from;
    int to;
    int weight;
};

bool relax(const edge_t& e, double median, std::vector<double>& distances) {
    auto weight = median - e.weight;
    if(distances[e.from] + weight < distances[e.to]) {
        distances[e.to] = distances[e.from] + weight;
        return true;
    }
    return false;
}

bool bellman_ford(double median, int v, const std::vector<edge_t> & edges) {
    std::vector<double> distances(v, 1000000);
    distances[0] = 0;
    int s = 0;
    while(true) {
        if(s > v) return false;
        bool relaxed = false;

        for (const auto& e : edges) {
            relaxed = std::max(relaxed, relax(e, median, distances));
        }
        if(!relaxed) return true;
        s++;
    }
}

struct node {
    std::set<int> neighbors;
};

void dfs_acyclic(int i, bool& contains_cycle, std::vector<int>& color, const std::vector<node>& graph) {
    color[i] = 1;
    for (auto j : graph[i].neighbors) {
        if(contains_cycle) return;
        if(color[j] == 0) dfs_acyclic(j, contains_cycle, color, graph);
        else if(color[j] == 2) continue;
        else {
            contains_cycle = true;
            return;
        }
    }
    color[i] = 2;
}

bool is_acyclic(int n, int m, const std::vector<edge_t>& edges) {
    std::vector<node> graph(n);
    for (int i = 0; i < m; i++) {
        int u = edges[i].from;
        int v = edges[i].to;
        if(graph[u].neighbors.count(v) == 0)
            graph[u].neighbors.emplace(v);
    }
    bool contains_cycle = false;
    std::vector<int> color(n, 0);
    for (int i = 0; i < n; i++) {
        if(contains_cycle) break;
        if(color[i] == 0) dfs_acyclic(i, contains_cycle, color, graph);
    }
    return !contains_cycle;
}

void solve_case() {
    int n; std::cin >> n;
    int v = 0;
    std::map<std::string, int> m;
    auto get_or_add = [&](const std::string& x) -> int {
        if(m.count(x)) {
            return m[x];
        }
        else {
            return (m[x] = v++);
        }
    };
    std::vector<edge_t> edges(n);
    int max_length = 1000000;
    for (int i = 0; i < n; i++) {
        std::string word;
        std::cin >> word;
        int w = (int)word.length();
        max_length = std::max(max_length, w);
        std::string in = {word[0], word[1]}, out = {word[w-2], word[w-1]};
        int a = get_or_add(in), b = get_or_add(out);
        edges[i] = {.from = a, .to = b, .weight = w};
    }
    if(is_acyclic(v, n, edges)) {
        std::cout<<"NIE\n";
    } else {
        double l = 1, r = max_length;
        while (r - l > 0.000005) {
            auto mid = (l + r) / 2;
            if (!bellman_ford(mid, v, edges)) l = mid;
            else r = mid;
        }
        std::cout << std::fixed << std::setprecision(4) << std::round(10000.0 * l) / 10000.0 << "\n";
    }

}

int main() {
    std::cin.tie(0);
    std::cout.tie(0);
    std::ios_base::sync_with_stdio(false);
    int Z; std::cin >> Z;
    while(Z--) solve_case();
    return 0;
}