#pragma once
#include <cstdint>

namespace inertial {
enum class Plane : uint8_t { PitchYaw = 0, PitchRoll = 1, YawRoll = 2 };

enum class Rotation : uint8_t { Flat = 0, Right = 1, Left = 2 };

enum class Source : uint8_t { Stick = 0, Physical = 1, Hybrid = 2, Automatic = 3 };
} // namespace inertial
