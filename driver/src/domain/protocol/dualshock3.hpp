#pragma once
#include "adapter.hpp"

namespace sony {
inline std::optional<ControllerState> dualShock3(std::span<const uint8_t> report) {
  if (report.size() != 49 || report[0] != 1 || report[1] == 255)
    return {};
  ControllerState state;
  constexpr std::array<unsigned, 11> bits{14, 13, 15, 12, 10, 11, 1, 2, 3, 0, 16};
  const unsigned keys = word(report, 2) | (unsigned(report[4]) << 16);
  for (size_t i = 0; i < bits.size(); ++i)
    if (keys & (1u << bits[i]))
      state.buttons |= 1u << i;
  const auto d = report[2] >> 4;
  state.hat = direction((d & 1) | ((d & 2) << 2) | ((d & 4) >> 1) | ((d & 8) >> 1));
  for (size_t i = 0; i < 4; i++) {
    int axis = report[6 + i] * 257 - 32768;
    state.axes[i] = int16_t(i % 2 ? -1 - axis : axis);
  }
  for (size_t i = 0; i < 2; i++)
    state.triggers[i] = report[18 + i] * 1023 / 255;
  return state;
}
} // namespace sony
