#pragma once
#include "adapter.hpp"

namespace sony {
enum class Family { Other, DualShock4, DualSense };

constexpr Family family(int vid, int pid) {
  if (vid != 0x054c)
    return Family::Other;
  switch (pid) {
  case 0x05c4:
  case 0x09cc:
    return Family::DualShock4;
  case 0x0ce6:
  case 0x0df2:
    return Family::DualSense;
  default:
    return Family::Other;
  }
}

inline bool checksum(std::span<const uint8_t> data) {
  if (data.size() != 78)
    return false;
  uint32_t crc = UINT32_MAX;
  auto update = [&](uint8_t byte) {
    crc ^= byte;
    for (int bit = 0; bit < 8; ++bit)
      crc = (crc >> 1) ^ ((crc & 1) ? 0xedb88320u : 0u);
  };
  update(0xa1);
  for (auto byte : data.first(74))
    update(byte);
  return ~crc == (word(data, 74) | (uint32_t(word(data, 76)) << 16));
}

inline std::optional<ControllerState> bluetooth(Family model, std::span<const uint8_t> data) {
  if (model == Family::Other || data.empty())
    return {};
  size_t trigger = 7, buttons = 4;
  if (data[0] == 1 && data.size() == 10) {
    data = data.subspan(1);
  } else if (checksum(data)) {
    if (model == Family::DualShock4 && data[0] == 17 && (data[1] & 128)) {
      data = data.subspan(3);
    } else if (model == Family::DualSense && data[0] == 49) {
      data = data.subspan(2);
      trigger = 4;
      buttons = 7;
    } else {
      return {};
    }
  } else {
    return {};
  }
  ControllerState state;
  state.hat = data[buttons] & 15;
  if (state.hat > 8)
    return {};
  auto face = data[buttons] >> 4;
  auto extra = data[buttons + 1];
  state.buttons = ((face & 6) >> 1) | ((face & 1) << 2) | (face & 8) | ((extra & 3) << 4) | (extra & 192) |
                  ((extra & 16) << 5) | ((extra & 32) << 3);
  for (size_t i = 0; i < 4; ++i) {
    const int axis = int(data[i]) * 257 - 32768;
    state.axes[i] = int16_t(i % 2 ? -1 - axis : axis);
  }
  for (size_t i = 0; i < 2; ++i)
    state.triggers[i] = data[trigger + i] * 1023 / 255;
  return state;
}
} // namespace sony
