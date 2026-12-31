#pragma once
#include <cstdint>

namespace nintendo {
enum class Command : uint8_t { Full = 3, Factory = 0x10, Lights = 0x30, Motion = 0x40, Vibration = 0x48 };

enum class Reply { Waiting, Accepted, Rejected };
} // namespace nintendo
