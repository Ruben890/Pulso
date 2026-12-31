#pragma once
#include <cstdint>

namespace share {
enum class Message : uint8_t { Hello = 1, Raw, Input, Output, Input64 };
} // namespace share
