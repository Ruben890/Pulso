#pragma once
#include "domain/haptics.hpp"
#include <array>
#include <cstdint>

namespace xboxble {
using Report = std::array<uint8_t, 9>;
constexpr uint8_t reportId = 3;

constexpr bool supportsPulse(int vendor, int product, bool wireless, bool published, unsigned outputBits) {
  constexpr std::array variants{0x02e0, 0x02fd, 0x0b05, 0x0b13, 0x0b20, 0x0b22};
  for (auto id : variants)
    if (product == id)
      return vendor == 0x045e && wireless && !published && outputBits == 64;
  return false;
}

constexpr Report encode(const haptics::Effect &e) {
  return {reportId,
          uint8_t(e.left || e.right ? 15 : 3),
          uint8_t(e.left),
          uint8_t(e.right),
          uint8_t(e.low),
          uint8_t(e.high),
          uint8_t((e.milliseconds + 9) / 10),
          0,
          0};
}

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
