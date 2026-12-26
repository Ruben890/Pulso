#pragma once
#include "adapter.hpp"
#include "dualshock3.hpp"
#include <algorithm>

namespace sony {
enum class Family { Other, DualShock3, DualShock4, DualSense, DualSenseEdge };

constexpr bool isDualSense(Family model) {
  return model == Family::DualSense || model == Family::DualSenseEdge;
}

constexpr Family family(int vid, int pid) {
  if (vid != 0x054c)
    return Family::Other;
  switch (pid) {
  case 0x0268:
    return Family::DualShock3;
  case 0x05c4:
  case 0x09cc:
    return Family::DualShock4;
  case 0x0ce6:
    return Family::DualSense;
  case 0x0df2:
    return Family::DualSenseEdge;
  default:
    return Family::Other;
  }
}

inline uint32_t reportCRC(uint8_t header, std::span<const uint8_t> data) {
  uint32_t crc = UINT32_MAX;
  auto update = [&](uint8_t byte) {
    crc ^= byte;
    for (int bit = 0; bit < 8; ++bit)
      crc = (crc >> 1) ^ ((crc & 1) ? 0xedb88320u : 0u);
  };
  update(header);
  for (auto byte : data)
    update(byte);
  return ~crc;
}

inline bool checksum(std::span<const uint8_t> data) {
  return data.size() == 78 &&
         reportCRC(0xa1, data.first(74)) == (word(data, 74) | (uint32_t(word(data, 76)) << 16));
}

enum class Link { USB, Bluetooth };

struct Touch {
  bool active{};
  uint8_t id{};
  uint16_t x{}, y{};
};

struct Reading {
  ControllerState input;
  std::array<int16_t, 3> gyro{}, acceleration{};
  std::array<Touch, 2> contacts{};
  std::optional<unsigned> battery;
  bool extended{};
};

inline std::optional<Reading> decode(Family model, Link link, std::span<const uint8_t> data) {
  if (model == Family::Other || data.empty())
    return {};
  if (model == Family::DualShock3) {
    auto input = dualShock3(data);
    if (!input)
      return {};
    Reading result;
    result.input = *input;
    return result;
  }
  size_t trigger = 7, buttons = 4;
  Reading reading{};
  if (link == Link::USB) {
    if (data.size() != 64 || data[0] != 1)
      return {};
    data = data.subspan(1);
    if (isDualSense(model)) {
      trigger = 4;
      buttons = 7;
    }
    reading.extended = true;
  } else if (data[0] == 1 && data.size() == 10) {
    data = data.subspan(1);
  } else if (checksum(data)) {
    reading.extended = true;
    if (model == Family::DualShock4 && data[0] == 17 && (data[1] & 128)) {
      data = data.subspan(3);
    } else if (isDualSense(model) && data[0] == 49) {
      data = data.subspan(2);
      trigger = 4;
      buttons = 7;
    } else {
      return {};
    }
  } else {
    return {};
  }
  auto &state = reading.input;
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
  if (!reading.extended)
    return reading;
  const bool ds4 = model == Family::DualShock4;
  const auto special = data[buttons + 2];
  state.buttons |= uint64_t(special & (ds4 ? 3 : 7)) << 10;
  if (model == Family::DualSenseEdge)
    state.buttons |= uint64_t(special >> 4) << 13;
  const size_t motion = ds4 ? 12 : 15;
  for (size_t i = 0; i < 3; ++i) {
    reading.gyro[i] = int16_t(word(data, motion + 2 * i));
    reading.acceleration[i] = int16_t(word(data, motion + 6 + 2 * i));
  }
  const auto power = data[ds4 ? 29 : 52];
  const unsigned level = power & 15;
  const unsigned status = ds4 ? ((power >> 4) & 1) : (power >> 4);
  if (status == 2 || (ds4 && status == 1 && level == 11))
    reading.battery = 100;
  else if (status < 2 && level <= 10)
    reading.battery = std::min(100u, 10 * level + 5);
  if (!ds4 || data[32]) {
    for (size_t i = 0; i < 2; ++i) {
      const auto pos = (ds4 ? 34 : 32) + i * 4;
      reading.contacts[i] = {!(data[pos] & 128), uint8_t(data[pos] & 127),
                             uint16_t(data[pos + 1] | ((data[pos + 2] & 15) << 8)),
                             uint16_t((data[pos + 2] >> 4) | (data[pos + 3] << 4))};
    }
  }
  return reading;
}

inline std::optional<ControllerState> bluetooth(Family model, std::span<const uint8_t> data) {
  auto reading = decode(model, Link::Bluetooth, data);
  if (!reading)
    return {};
  return reading->input;
}
} // namespace sony
