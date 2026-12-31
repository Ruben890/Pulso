#pragma once
#include "context.hpp"

namespace hid::descriptor {
inline bool usage(Context &state, ShortItem item) {
  if (state.usages.size() >= limits::maxEntries)
    return false;
  state.usages.push_back(item.usage(state.globals.page));
  return true;
}

inline bool beginRange(Context &state, ShortItem item) {
  if (state.first)
    return false;
  state.first = item.usage(state.globals.page);
  return true;
}

inline bool endRange(Context &state, ShortItem item) {
  if (!state.first)
    return false;
  const auto first = *state.first;
  const auto last = item.usage(state.globals.page);
  if ((last >> 16) != (first >> 16) || last < first ||
      last - first >= limits::maxEntries - state.usages.size())
    return false;
  for (unsigned i = 0; i <= last - first; ++i)
    state.usages.push_back(first + i);
  state.first.reset();
  return true;
}
} // namespace hid::descriptor
