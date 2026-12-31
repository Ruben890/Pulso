#pragma once
#include "inputs.hpp"

namespace hid::descriptor {
template <auto Bits> bool report(Context &state, ShortItem item) {
  const auto &g = state.globals;
  if (state.first || !state.depth || !g.width || g.width > limits::maxWidth || !g.count ||
      g.count > limits::maxEntries || g.id >= limits::reportIds || (state.numbered && !g.id))
    return false;
  auto &offset = (state.layout.*Bits)[g.id];
  const auto length = g.width * g.count;
  if (length > limits::maxBits - offset)
    return false;
  if constexpr (Bits == &Layout::bits) {
    if (!addInput(state, offset, item.value))
      return false;
  }
  offset += length;
  return true;
}
} // namespace hid::descriptor
