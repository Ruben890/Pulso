#pragma once
#include "hid/dispatch.hpp"
#include "hid/reader.hpp"
#include <utility>

namespace hid {
inline std::optional<Layout> parse(std::span<const uint8_t> bytes) {
  if (bytes.size() > descriptor::limits::maxBytes)
    return std::nullopt;
  descriptor::Context state;
  while (!bytes.empty()) {
    auto item = descriptor::read(bytes);
    if (!item || !descriptor::apply(state, *item))
      return std::nullopt;
  }
  if (!state.complete())
    return std::nullopt;
  state.layout.capabilities.evidence = Evidence::Detected;
  return std::move(state.layout);
}
} // namespace hid
