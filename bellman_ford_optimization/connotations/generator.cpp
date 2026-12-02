#include <iostream>
#include <fstream>
#include <string>
#include <random>
#include <map>
#include <algorithm>

std::random_device rd;
size_t generate_random_number() {
    std::mt19937_64 gen(rd());
    size_t random_number = gen();
    return random_number;
}

std::string random_string( size_t length )
{
    auto randchar = []() -> char
    {
        const char charset[] = "abcdefghijklmnopqrstuvwxyz";
        const size_t max_index = (sizeof(charset) - 1);
        return charset[ generate_random_number() % max_index ];
    };
    std::string str(length,0);
    std::generate_n( str.begin(), length, randchar );
    return str;
}

int main() {
    int z; std::cin >> z;
    const char* filename = "test.gen";
    std::ofstream out(filename, std::ios_base::out);
    out << z << "\n";
    for (int i = 0; i < z; i++) {
        int n = int(generate_random_number() % 9990) + 10;
        out << n << "\n";
        for (int j = 0; j < n; j++) {
            out << random_string(generate_random_number() % 98 + 2) << "\n";
        }
    }
    out.close();
}