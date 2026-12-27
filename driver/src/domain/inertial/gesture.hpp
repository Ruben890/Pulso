#pragma once
#include "orientation.hpp"
#include <algorithm>
#include <cstdint>

namespace inertial {
enum class Gesture : uint8_t {
  None,
  Shake,
  Forward,
  Back,
  Left,
  Right,
  Turn,
  Pitch,
  Roll,
  Up,
  Down,
  Circle,
  Oscillate,
  Throw,
  Alternate,
  Center
};

struct GestureProfile {
  Gesture kind{};
  double duration = 0.45, intensity = 1, cycles = 3, cooldown = 0.1;
};

class GesturePlayer {
  GestureProfile active{};
  double elapsed{}, remaining{};

public:
  void start(GestureProfile profile) {
    if (remaining > 0 || !std::isfinite(profile.duration) || !std::isfinite(profile.intensity) ||
        !std::isfinite(profile.cycles) || !std::isfinite(profile.cooldown))
      return;
    active = profile;
    active.duration = std::clamp(profile.duration, 0.1, 4.);
    active.cycles = std::clamp(profile.cycles, 1., std::min(12., active.duration * 10));
    active.intensity = std::clamp(profile.intensity, 0., 3.);
    elapsed = 0;
    remaining = active.duration + std::clamp(profile.cooldown, 0., 3.);
  }

  bool turning() const { return active.kind == Gesture::Turn && elapsed < active.duration; }

  void apply(Sample &sample, double dt) {
    remaining = std::max(0., remaining - dt);
    if (elapsed >= active.duration || active.kind == Gesture::None)
      return;
    const double phase = std::min(1., (elapsed + dt * 0.5) / active.duration);
    elapsed += dt;
    const double envelope = std::sin(std::numbers::pi * phase);
    const double strength = active.intensity * envelope * envelope;
    const double angle = 2 * std::numbers::pi * phase * active.cycles;
    const double speed = 90 * strength / active.duration;
    auto &g = sample.gyro;
    auto &a = sample.acceleration;
    switch (active.kind) {
    case Gesture::Shake:
      a[0] += strength * std::sin(angle);
      break;
    case Gesture::Forward:
      g[0] -= speed;
      break;
    case Gesture::Back:
    case Gesture::Pitch:
      g[0] += speed;
      break;
    case Gesture::Left:
      g[2] += speed;
      break;
    case Gesture::Right:
    case Gesture::Roll:
      g[2] -= speed;
      break;
    case Gesture::Turn:
      g[1] += speed;
      break;
    case Gesture::Up:
      a[1] += strength;
      break;
    case Gesture::Down:
      a[1] -= strength;
      break;
    case Gesture::Circle:
      a[0] += strength * std::cos(angle);
      a[2] += strength * std::sin(angle);
      break;
    case Gesture::Oscillate:
      g[2] += speed * std::sin(angle);
      break;
    case Gesture::Throw:
      g[0] -= speed;
      a[2] -= strength;
      break;
    case Gesture::Alternate:
      a[1] += strength * std::sin(angle);
      break;
    default:
      break;
    }
  }
};
} // namespace inertial
