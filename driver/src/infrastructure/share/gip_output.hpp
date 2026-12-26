#pragma once
#include "domain/model.hpp"
#include <span>

inline void writeGipState(std::span<uint8_t> report, const ControllerState &state) {
  if (report.size() < 18 || report[0] != 0x20)
    return;
  const auto bits = state.buttons;
  report[4] = (report[4] & 3) | ((bits & 15) << 4) | ((bits >> 6) & 12);
  report[5] = (report[5] & 15) | (bits & 240);
  auto word = [&](size_t offset, uint16_t v) {
    report[offset] = v & 255;
    report[offset + 1] = v >> 8;
  };
  for (size_t i = 0; i < 2; i++)
    word(6 + i * 2, state.triggers[i]);
  for (size_t i = 0; i < 4; i++)
    word(10 + i * 2, state.axes[i]);
}
