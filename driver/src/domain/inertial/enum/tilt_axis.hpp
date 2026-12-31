#pragma once
#include <cstdint>

namespace inertial {
enum class TiltAxis : uint8_t { Automatic = 0, Pitch = 1, Yaw = 2, Roll = 3, PitchRoll = 4 };
} // namespace inertial
