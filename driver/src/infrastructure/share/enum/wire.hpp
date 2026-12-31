#pragma once
#include <cstdint>

namespace share {
enum class Access : uint8_t { Read = 1, Rumble = 3 };

enum class Message : uint8_t { Hello = 1, Raw = 2, Input = 3, Output = 4, Input64 = 5 };

enum class ReadResult { Pending, Complete, Closed };
} // namespace share
