#pragma once
#include <cstdint>

namespace dsu {
enum class Type : uint32_t { Version = 0x100000, Ports = 0x100001, Data = 0x100002 };
} // namespace dsu
