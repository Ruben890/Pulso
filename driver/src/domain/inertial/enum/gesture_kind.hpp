#pragma once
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
} // namespace inertial
