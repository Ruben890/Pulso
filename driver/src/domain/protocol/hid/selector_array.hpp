#pragma once
#include "field.hpp"
#include <vector>

namespace hid {
struct SelectorArray {
  Field first;
  unsigned count;
  std::vector<uint32_t> usages;
  bool nullState;

  template <class Emit> bool visit(std::span<const uint8_t> report, Emit emit) const {
    auto slot = first;
    for (unsigned i = 0; i < count; ++i, slot.offset += slot.width) {
      auto raw = slot.read(report);
      if (!raw)
        return false;
      if (*raw < slot.minimum || *raw > slot.maximum) {
        if (nullState)
          continue;
        return false;
      }
      auto index = size_t(*raw - slot.minimum);
      if (index >= usages.size())
        return false;
      if (usages[index] & 0xffff)
        emit(usages[index]);
    }
    return true;
  }
};
} // namespace hid
