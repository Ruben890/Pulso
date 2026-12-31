#pragma once
#include <cstdint>

namespace hid {
struct Globals {
  uint32_t page{}, width{}, count{}, id{};
  int64_t minimum{}, maximum{}, physicalMin{}, physicalMax{};
};
} // namespace hid
