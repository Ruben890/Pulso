#pragma once
#include "../enum/item.hpp"

namespace hid::descriptor {
struct ShortItem {
  Item kind;
  unsigned size;
  uint32_t value;
  int64_t signedValue;

  uint32_t usage(uint32_t page) const { return size == 4 ? value : (page << 16) | value; }
};
} // namespace hid::descriptor
