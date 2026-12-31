#pragma once
#include "context.hpp"
#include <algorithm>

namespace hid::descriptor {
inline bool validBounds(const Globals &g) {
  if (g.maximum < g.minimum || g.physicalMax < g.physicalMin)
    return false;
  const auto limit = int64_t{1} << (g.width - unsigned(g.minimum < 0));
  return g.maximum < limit && g.minimum >= -limit;
}

inline bool addArray(Context &state, unsigned offset, uint32_t flags) {
  const auto &g = state.globals;
  state.selectors += state.usages.size();
  state.slots += g.count;
  if (state.selectors > limits::maxEntries || state.slots > limits::maxEntries)
    return false;
  for (auto u : state.usages)
    state.layout.capabilities.buttons += (u >> 16) == limits::buttonPage && (u & 0xffff);
  state.layout.arrays.push_back(
      {{0, offset, g.width, g.id, g.minimum, g.maximum, g.physicalMin, g.physicalMax, false},
       g.count,
       state.usages,
       bool(flags & limits::nullState)});
  return true;
}

inline bool addFields(Context &state, unsigned offset, uint32_t flags) {
  const auto &g = state.globals;
  if (state.layout.fields.size() + g.count > limits::maxEntries)
    return false;
  for (unsigned i = 0; i < g.count; ++i) {
    const auto u = state.usages[std::min<size_t>(i, state.usages.size() - 1)];
    state.layout.fields.push_back({u, offset + i * g.width, g.width, g.id, g.minimum, g.maximum,
                                   g.physicalMin, g.physicalMax, bool(flags & limits::relative)});
    auto &caps = state.layout.capabilities;
    caps.buttons += (u >> 16) == limits::buttonPage;
    caps.axes += u >= limits::firstAxis && u <= limits::lastAxis;
    caps.hat |= u == limits::hat;
  }
  return true;
}

inline bool addInput(Context &state, unsigned offset, uint32_t flags) {
  if (!state.pad || (flags & limits::constant) || state.usages.empty())
    return true;
  if (!validBounds(state.globals))
    return false;
  if (flags & limits::variable)
    return addFields(state, offset, flags);
  if (flags & limits::relative)
    return true;
  return addArray(state, offset, flags);
}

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
