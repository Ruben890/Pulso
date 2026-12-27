#pragma once
#include <array>
#include <cmath>
#include <numbers>

namespace inertial {
using Vector = std::array<double, 3>;

struct Orientation {
  double w = 1, x{}, y{}, z{};

  void advance(Vector degrees, double seconds) {
    if (!(seconds > 0 && seconds <= 0.1))
      return;
    rotate({degrees[0] * seconds, degrees[1] * seconds, degrees[2] * seconds});
  }

  void rotate(Vector degrees) {
    const auto [a, b, c] = degrees;
    const double length = std::hypot(a, b, c);
    if (!std::isfinite(length) || length < 1e-10)
      return;
    const double half = length * std::numbers::pi / 360;
    const double scale = std::sin(half) / length, real = std::cos(half);
    Orientation q{w * real - scale * (x * a + y * b + z * c), x * real + scale * (w * a + y * c - z * b),
                  y * real + scale * (w * b + z * a - x * c), z * real + scale * (w * c + x * b - y * a)};
    const double norm = std::sqrt(q.w * q.w + q.x * q.x + q.y * q.y + q.z * q.z);
    if (std::isfinite(norm) && norm > 0)
      *this = {q.w / norm, q.x / norm, q.y / norm, q.z / norm};
  }

  Vector local(Vector world) const {
    const auto [a, b, c] = world;
    return {(1 - 2 * (y * y + z * z)) * a + 2 * (x * y + w * z) * b + 2 * (x * z - w * y) * c,
            2 * (x * y - w * z) * a + (1 - 2 * (x * x + z * z)) * b + 2 * (y * z + w * x) * c,
            2 * (x * z + w * y) * a + 2 * (y * z - w * x) * b + (1 - 2 * (x * x + y * y)) * c};
  }

  Vector gravity() const { return local({0, 1, 0}); }
};

struct Sample {
  Vector gyro{}, acceleration{0, 1, 0};
};
} // namespace inertial
