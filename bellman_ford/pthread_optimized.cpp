#include <iostream>
#include <vector>
#include <atomic>
#include <condition_variable>
#include <thread>

const int threads_num = 16;

int n;
short* weights;
int* distances;


std::mutex m;
std::condition_variable cv;
std::atomic<int> num_t = 0;
std::atomic<bool> global_relaxed(false);
std::atomic<bool> stop(false);

const int INF = 1e6;

bool relax(int v, int u) {
    int weight = weights[u * n + v];
    if (distances[u] + weight < distances[v]) {
        distances[v] = distances[u] + weight;
        return true;
    }
    return false;
}

void thread_run(int a, int b) {
    int iter = 0;
    for (iter = 0; iter < n; iter++) {
        if(stop) return;

        bool local_relaxed = false;
        for (int v = a; v < b; v++) {
            for (int u = 0; u < n; u++) {
                if (u == v) continue;
                if (relax(v, u)) local_relaxed = true;
            }
        }
        if (local_relaxed)
            global_relaxed = true;
        std::unique_lock<std::mutex> lock(m);
        num_t++;

        if (num_t < threads_num) { // I'm not the last one
            cv.wait(lock);
        } else { // I'm the last one
            // Last thread resets shared state
            bool should_stop = !global_relaxed;
            global_relaxed = false;
            num_t = 0;
            cv.notify_all();
            if (should_stop) stop = true;
        }

    }

}

bool bellman_ford() {
    for (int i = 0; i < n; i++) distances[i] = INF;
    distances[0] = 0;
    std::vector<std::thread> threads;
    for (int i = 0; i < threads_num; i++) {
        int a = (n / threads_num) * i;
        int b = (i == threads_num - 1) ? n : n / threads_num * (i + 1);
        threads.emplace_back(thread_run, a, b);
    }
    for (int i = 0; i < threads_num; i++) {
        threads[i].join();
    }
    return stop;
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