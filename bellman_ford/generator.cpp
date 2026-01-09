#include <iostream>
#include <fstream>
#include <random>
#include <vector>

std::random_device rd;
std::mt19937_64 gen(rd());

int rand_int(int l, int r) {
    std::uniform_int_distribution<int> dist(l, r);
    return dist(gen);
}

int main() {
    int n;
    std::cin >> n;
    const char* filename = "test.gen";
    std::ofstream out(filename);

    std::vector<int> h(n);
    for (int i = 0; i < n; i++) h[i] = rand_int(-100, 100);

    out << n << "\n";
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < n; j++) {
            int w = 0;
            if (i != j) {
                int base = rand_int(0, 50);
                w = base + h[j] - h[i];
            }
            out << w << " \n"[j == n - 1];
        }
    }
    out.close();
}
