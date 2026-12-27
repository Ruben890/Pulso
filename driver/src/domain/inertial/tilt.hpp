#pragma once
#include "orientation.hpp"
#include <algorithm>

namespace inertial {
inline Orientation neutralPose(bool vertical) {
  constexpr double half = std::numbers::sqrt2 / 2;
  return vertical ? Orientation{half, half, 0, 0} : Orientation{};
}

// Relative quaternion conjugate(current) * target, expressed in local sensor axes.
inline Vector tiltRate(const Orientation &current, bool vertical, double x, double y, double limit,
                       double alpha, double dt) {
  auto target = neutralPose(vertical);
  const double angle = std::isfinite(limit) ? std::clamp(limit, 1., 90.) : 45.;
  Vector offset{-y * angle, 0, 0};
  offset[vertical ? 1 : 2] = -x * angle;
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
