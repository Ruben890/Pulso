#pragma once
#include "context.hpp"

namespace hid::descriptor {
inline bool page(Context &state, ShortItem item) {
  if (item.value > limits::maxPage)
    return false;
  state.globals.page = item.value;
  return true;
}

template <auto Member> bool assign(Context &state, ShortItem item) {
  state.globals.*Member = item.value;
  return true;
}

template <auto Member> bool minimum(Context &state, ShortItem item) {
  state.globals.*Member = item.signedValue;
  return true;
}

template <auto Min, auto Max> bool maximum(Context &state, ShortItem item) {
  state.globals.*Max = state.globals.*Min < 0 ? item.signedValue : int64_t(item.value);
  return true;
}

inline bool reportId(Context &state, ShortItem item) {
  const auto &layout = state.layout;
  if (item.size != 1 || !item.value || item.value >= limits::reportIds || layout.bits[0] ||
      layout.outputBits[0] || layout.featureBits[0])
    return false;
  state.numbered = true;
  state.globals.id = item.value;
  return true;
}

inline bool push(Context &state, ShortItem) {
  if (state.stack.size() >= limits::maxDepth)
    return false;
  state.stack.push_back(state.globals);
  return true;
}

inline bool pop(Context &state, ShortItem) {
  if (state.stack.empty())
    return false;
  state.globals = state.stack.back();
  state.stack.pop_back();
  return true;
}
} // namespace hid::descriptor
