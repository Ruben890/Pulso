#pragma once
#include "adapter.hpp"

namespace nintendo {
enum class Model { Other, Left, Right, Pro };

constexpr Model model(int vendor, int product) {
  if (vendor != 0x057e)
    return Model::Other;
  switch (product) {
  case 0x2006:
    return Model::Left;
  case 0x2007:
    return Model::Right;
  case 0x2009:
    return Model::Pro;
  default:
    return Model::Other;
  }
}

struct Sample {
  std::array<int16_t, 3> acceleration{}, rotation{};
};

struct Reading {
  ControllerState input;
  std::array<Sample, 3> motion{};
  std::optional<unsigned> battery;
  bool charging{};
};

inline std::optional<Reading> decode(Model kind, std::span<const uint8_t> bytes) {
  if (kind == Model::Other || bytes.size() != 49 || bytes[0] != 0x30)
    return {};
  Reading result;
  auto &s = result.input;
  unsigned level = bytes[2] >> 5;
  if (level <= 4)
    result.battery = level * 25;
  result.charging = bytes[2] & 16;
  auto stick = [&](size_t offset, size_t index) {
    int x = word(bytes, offset) & 4095;
    int y = word(bytes, offset + 1) >> 4;
    s.axes[index] = int16_t((x - 2048) * 16);
    s.axes[index + 1] = int16_t((y - 2048) * 16);
  };
  int right = bytes[3], middle = bytes[4], left = bytes[5];
  if (kind != Model::Right) {
    stick(6, 0);
    s.buttons |= ((left & 64) >> 2) | ((middle & 8) << 3) | ((middle & 1) << 9) | ((middle & 32) << 6);
    s.triggers[0] = left & 128 ? 1023 : 0;
    s.hat = direction(((left & 5) << 1) | ((left & 10) >> 1));
  }
  if (kind != Model::Left) {
    stick(9, 2);
    s.buttons |= ((right & 12) >> 2) | ((right & 3) << 2) | ((right & 64) >> 1) | ((middle & 4) << 5) |
                 ((middle & 2) << 7) | ((middle & 16) << 6);
    s.triggers[1] = right & 128 ? 1023 : 0;
  }
  for (size_t k = 0; k < 3; ++k)
    for (size_t axis = 0; axis < 3; ++axis) {
      size_t offset = 13 + 12 * k + 2 * axis;
      result.motion[k].acceleration[axis] = int16_t(word(bytes, offset));
      result.motion[k].rotation[axis] = int16_t(word(bytes, offset + 6));
    }
  return result;
}

class Pair {
  std::optional<Reading> left, right;

public:
  bool update(Model side, std::span<const uint8_t> report) {
    if (side != Model::Left && side != Model::Right)
      return false;
    auto value = decode(side, report);
    if (!value)
      return false;
    (side == Model::Left ? left : right) = *value;
    return true;
  }

  const std::optional<Reading> &current(Model side) const { return side == Model::Left ? left : right; }

  void disconnect(Model side) {
    if (side == Model::Left)
      left.reset();
    if (side == Model::Right)
      right.reset();
  }

  ControllerState combined() const {
    if (!left || !right)
      return {};
    auto state = left->input;
    state.buttons |= right->input.buttons;
    state.axes[2] = right->input.axes[2];
    state.axes[3] = right->input.axes[3];
    state.triggers[1] = right->input.triggers[1];
    return state;
  }
};
} // namespace nintendo
