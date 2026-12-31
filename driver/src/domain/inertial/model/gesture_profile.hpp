#pragma once
#include "../enum/gesture_kind.hpp"

namespace inertial {
struct GestureProfile {
  Gesture kind = Gesture::None;
  double duration = 0.45, intensity = 1, cycles = 3, cooldown = 0.1;
};
} // namespace inertial
