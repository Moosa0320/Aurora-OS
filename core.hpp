#pragma once
#include <array>
#include <algorithm>
#include <istream>
#include <string>
#include <vector>

struct Slice { int job, duration; };
inline std::vector<Slice> schedule(int quantum) {
    std::array remaining{6, 3, 5, 2};
    std::vector<Slice> result;
    for (int left = 16; left > 0;) {
        for (int i = 0; i < 4; ++i) {
            if (!remaining[i]) continue;
            int n = quantum > 0 ? std::min(remaining[i], quantum) : remaining[i];
            result.push_back({i, n});
            remaining[i] -= n;
            left -= n;
        }
    }
    return result;
}

inline long usedMiB(std::istream &input) {
    long total = -1, available = -1, value;
    std::string key, suffix;
    while (input >> key >> value) {
        if (key == "MemTotal:") total = value;
        if (key == "MemAvailable:") available = value;
        std::getline(input, suffix);
    }
    return available >= 0 && total >= available ? (total - available)/1024 : -1;
}
