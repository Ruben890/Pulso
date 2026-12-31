#pragma once
#include "context.hpp"

namespace hid::descriptor {
inline bool beginCollection(Context &state, ShortItem item) {
  if (state.first || state.depth >= limits::maxDepth)
    return false;
  if (!state.depth) {
    const auto first = state.usages.empty() ? 0 : state.usages.front();
    state.pad = item.value == limits::application && (first == limits::joystick || first == limits::gamepad);
  }
  ++state.depth;
  return true;
}

inline bool endCollection(Context &state, ShortItem) {
  if (!state.depth)
    return false;
  if (!--state.depth)
    state.pad = false;
  return true;
}
} // namespace hid::descriptor
