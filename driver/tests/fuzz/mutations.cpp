#include "domain/model.hpp"
#include <array>
#include <iostream>
#include <random>
extern "C" int LLVMFuzzerTestOneInput(const uint8_t *, size_t);

int main() {
  std::mt19937 random(20261226);
  const std::array seeds{
      Bytes{68, 83, 85, 67, 233, 3, 12, 0, 98, 71, 155, 62, 3, 0, 0, 0, 2, 0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0},
      Bytes{5, 1, 9, 5, 161, 1, 9, 48, 21, 129, 37, 127, 117, 8, 149, 1, 129, 6, 192},
      Bytes{80, 76, 83, 79, 3, 2, 1, 0, 1, 0, 0, 0, 2},
      Bytes{32, 16, 7, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0}, Bytes(32)};
  for (int i = 0; i < 20000; i++) {
    auto sample = seeds[i % seeds.size()];
    if (i % 4 == 3)
      sample.resize(1 + random() % 2048);
    auto changes = 1 + random() % sample.size();
    for (size_t j = 0; j < changes; j++)
      sample[random() % sample.size()] = uint8_t(random());
    LLVMFuzzerTestOneInput(sample.data(), sample.size());
  }
  std::cout << "20000 deterministic parser mutations passed\n";
}
