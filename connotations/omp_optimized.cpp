#include <iostream>
#include <vector>
#include <iomanip>
#include <cmath>
#include <unordered_map>
#include <string>

struct test_case {
    int edges{};
    int vertices{};
    int max_length{};
    std::vector<int> from;
    std::vector<int> to;
    std::vector<int> weights;
};

bool bellman_ford(double median, int v, const test_case &tc) {
    std::vector<double> dist(v, 10000.0);
    dist[0] = 0.0;
    int iter = 0;
    while (1 + 1 == 2) {
        if (iter > v) return false;
        bool relaxed = false;
        for (int i = 0; i < tc.edges; ++i) {
            int f = tc.from[i];
            int t = tc.to[i];
            double w = median - tc.weights[i];
            if (dist[f] + w < dist[t]) {
                dist[t] = dist[f] + w;
                relaxed = true;
            }
        }
        if (!relaxed) return true;
        ++iter;
    }
}

void dfs_acyclic(int u,
                 bool &contains_cycle,
                 std::vector<int> &color,
                 std::vector<std::unordered_map<int,int>> &graph)
{
    color[u] = 1;
    for (auto &[v, _] : graph[u]) {
        if (contains_cycle) return;
        if (color[v] == 0) dfs_acyclic(v, contains_cycle, color, graph);
        else if (color[v] == 1) {      // back-edge
            contains_cycle = true;
            return;
        }
    }
    color[u] = 2;
}

bool is_acyclic(const test_case &tcase) {
    std::vector<std::unordered_map<int,int>> graph(tcase.vertices);
    std::vector<int> color(tcase.vertices, 0);

    for (int i = 0; i < tcase.edges; ++i) {
        int u = tcase.from[i];
        int v = tcase.to[i];
        if (graph[u].count(v) == 0)
            graph[u].emplace(v, v);
    }

    bool contains_cycle = false;
    for (int i = 0; i < tcase.vertices && !contains_cycle; ++i) {
        if (color[i] == 0) dfs_acyclic(i, contains_cycle, color, graph);
    }
    return !contains_cycle;
}

double solve_case(const test_case &tc) {
    if (is_acyclic(tc)) {
        return -1;
    } else {
        double l = 1.0, r = tc.max_length;
        while (r - l > 0.000005) {
            double mid = (l + r) / 2.0;
            if (!bellman_ford(mid, tc.vertices, tc))
                l = mid;
            else
                r = mid;
        }
        double ans = std::round(10000.0 * l) / 10000.0;
        return ans;
    }
}

void sanitise_case(test_case& ref) {
    int n;
    std::cin >> n;
    ref.edges = n;
    ref.vertices = 0;
    ref.max_length = 1;
    ref.from.resize(n);
    ref.to.resize(n);
    ref.weights.resize(n);

    std::unordered_map<short, int> m;
    m.reserve(n * 2);

    auto get_or_add = [&](char c1, char c2) -> int {
        auto key = short(c1 + 26 * c2);
        auto it = m.find(key);
        if (it != m.end()) return it->second;
        int id = ref.vertices++;
        m.emplace(key, id);
        return id;
    };

    for (int i = 0; i < n; ++i) {
        std::string word;
        std::cin >> word;
        int w = (int)word.size();
        ref.max_length = std::max(ref.max_length, w);
        int a = get_or_add(word[0], word[1]);
        int b = get_or_add(word[w-2], word[w-1]);
        ref.from[i] = a;
        ref.to[i] = b;
        ref.weights[i] = w;
    }

}

int main() {
    std::cin.tie(nullptr);
    std::ios_base::sync_with_stdio(false);
    int Z;
    std::cin >> Z;
    std::vector<test_case> cases(Z);
    for (int i = 0; i < Z; ++i) {
        sanitise_case(cases[i]);
    }
    double answers[Z];

#pragma omp parallel for
    for (int i = 0; i < (int)cases.size(); ++i) {
        answers[i] = solve_case(cases[i]);
    }

    for (int i = 0; i < Z; ++i) {
        double x = answers[i];
        if(x == -1) std::cout << "NIE\n";
        else std::cout << std::fixed << std::setprecision(4) << x << "\n";
    }

    return 0;
}
