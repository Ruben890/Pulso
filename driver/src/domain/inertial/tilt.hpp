#pragma once
#include "orientation.hpp"
#include <algorithm>
#include <cstdint>

namespace inertial {
enum class TiltAxis : uint8_t { Automatic, Pitch, Yaw, Roll, PitchRoll };

inline TiltAxis tiltAxis(uint8_t value) {
  return value <= uint8_t(TiltAxis::PitchRoll) ? TiltAxis(value) : TiltAxis::Automatic;
}

inline Vector axisOffset(TiltAxis axis, double amount, Vector fallback) {
  switch (axis) {
  case TiltAxis::Pitch:
    return {-amount, 0, 0};
  case TiltAxis::Yaw:
    return {0, -amount, 0};
  case TiltAxis::Roll:
    return {0, 0, -amount};
  case TiltAxis::PitchRoll:
    return {-amount / std::numbers::sqrt2, 0, amount / std::numbers::sqrt2};
  default:
    return fallback;
  }
}

inline Orientation neutralPose(bool vertical) {
  constexpr double half = std::numbers::sqrt2 / 2;
  return vertical ? Orientation{half, half, 0, 0} : Orientation{};
}

// Relative quaternion conjugate(current) * target, expressed in local sensor axes.
inline Vector tiltRate(const Orientation &current, bool vertical, Vector offset, double limit, double alpha,
                       double dt) {
  auto target = neutralPose(vertical);
  const double angle = std::isfinite(limit) ? std::clamp(limit, 1., 90.) : 45.;
  const double magnitude = std::hypot(offset[0], offset[1], offset[2]);
  for (double &value : offset)
    value *= angle / std::max(1., magnitude);
  target.rotate(offset);
  const auto [a, b, c, d] = current;
  const auto [w, i, j, k] = target;
  const double real = a * w + b * i + c * j + d * k;
  Vector delta{a * i - b * w - c * k + d * j, a * j + b * k - c * w - d * i, a * k - b * j + c * i - d * w};
  const double length = std::hypot(delta[0], delta[1], delta[2]);
  if (length < 1e-10)
    return {};
  const double degrees = 360 / std::numbers::pi * std::atan2(length, std::abs(real));
  const double speed = std::min(720., degrees * alpha / dt);
  for (auto &component : delta)
    component *= std::copysign(speed, real) / length;
  return delta;
}
} // namespace inertial
