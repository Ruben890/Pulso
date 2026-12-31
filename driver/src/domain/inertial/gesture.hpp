#pragma once
#include "const/gesture_effects.hpp"
#include "model/gesture_profile.hpp"
#include <algorithm>
#include <numbers>

namespace inertial {
class GesturePlayer {
  GestureProfile active{};
  Effect effect{};
  double elapsed{}, remaining{};

public:
  void start(GestureProfile profile) {
    if (remaining > 0 || !std::isfinite(profile.duration) || !std::isfinite(profile.intensity) ||
        !std::isfinite(profile.cycles) || !std::isfinite(profile.cooldown))
      return;
    active = profile;
    const auto index = gestureIndex(active.kind);
    effect = index < effects.size() ? effects[index] : nullptr;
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
    if (effect)
      effect(sample, {strength, angle, speed});
  }
};
} // namespace inertial
