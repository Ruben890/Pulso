#pragma once
#include <cstdint>

namespace inertial {
enum class TiltAxis : uint8_t { Automatic, Pitch, Yaw, Roll, PitchRoll };
} // namespace inertial
