#pragma once
#include <array>
#include <cmath>
#include <cstdint>
#include <optional>

namespace motion {
using Vector = std::array<int16_t, 3>;

struct Reading {
  std::array<int, 3> milliDegrees{}, milliGravity{};
  std::array<int, 2> touch{-1, -1};
  int battery = -1;
  std::array<int, 2> secondTouch{-1, -1};
};

enum class Layout { Standard, Rotated, Right };

inline Reading normalize(const Vector &gyro, const Vector &accel, Layout layout) {
  Reading result;
  auto scale = [&](const Vector &values, double divisor) {
    auto value = [&](size_t axis) { return int(std::lround(1000. * values[axis] / divisor)); };
    if (layout == Layout::Standard)
      return std::array{value(0), value(1), value(2)};
    int sign = layout == Layout::Right ? -1 : 1;
    return std::array{-sign * value(1), sign * value(2), -value(0)};
  };
  bool standard = layout == Layout::Standard;
  result.milliDegrees = scale(gyro, standard ? 16. : 14.2842);
  result.milliGravity = scale(accel, standard ? 8192. : 4096.);
  return result;
}
} // namespace motion
