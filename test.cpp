#include "core.hpp"
#include <sstream>
int main() {
    auto fcfs = schedule(0), rr = schedule(2);
    if (fcfs.size()!=4 || rr.size()!=9 || rr[5].job!=1 || rr[5].duration!=1) return 1;
    std::array<int,4> sum{};
    for (auto s : rr) sum.at(s.job) += s.duration;
    if (sum != std::array{6,3,5,2}) return 2;
    std::istringstream data("MemTotal: 8192 kB\nMemFree: 512 kB\nMemAvailable: 2048 kB\n");
    if (usedMiB(data)!=6 || usedMiB(data)!=-1) return 3;
}
