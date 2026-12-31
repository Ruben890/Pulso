#pragma once
#include <cstdint>

namespace inertial {
enum class Gesture : uint8_t {
  None = 0,
  Shake = 1,
  Forward = 2,
  Back = 3,
  Left = 4,
  Right = 5,
  Turn = 6,
  Pitch = 7,
  Roll = 8,
  Up = 9,
  Down = 10,
  Circle = 11,
  Oscillate = 12,
  Throw = 13,
  Alternate = 14,
  Center = 15
};
} // namespace inertial
