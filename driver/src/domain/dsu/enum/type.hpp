#pragma once
#include <cstdint>

namespace dsu {
enum class Type : uint32_t { Version = 0x100000, Ports, Data };
} // namespace dsu
