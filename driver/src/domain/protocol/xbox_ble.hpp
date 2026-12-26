#pragma once
#include <array>
#include <cstdint>

namespace xboxble {
using Report = std::array<uint8_t, 9>;
constexpr uint8_t reportId = 3;

constexpr bool supportsPulse(int vendor, int product, bool wireless, bool published, unsigned outputBits) {
  return vendor == 0x045e && product == 0x0b13 && wireless && !published && outputBits == 64;
}

// Fixed, finite pulse. No trigger motors, delay or repetitions.
constexpr Report pulse{reportId, 3, 0, 0, 25, 20, 15, 0, 0};
constexpr Report stop{reportId, 3, 0, 0, 0, 0, 0, 0, 0};

template <class Send, class Wait> bool testPulse(Send send, Wait wait) {
  const bool started = send(pulse);
  if (started)
    wait();
  const bool stopped = send(stop);
  return started && stopped;
}
} // namespace xboxble
