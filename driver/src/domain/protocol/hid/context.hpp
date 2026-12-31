#pragma once
#include "model/globals.hpp"
#include "model/layout.hpp"
#include "model/short_item.hpp"
#include <optional>
#include <vector>

namespace hid::descriptor {
struct Context {
  Globals globals;
  std::vector<Globals> stack;
  std::vector<uint32_t> usages;
  std::optional<uint32_t> first;
  Layout layout;
  unsigned depth{};
  size_t selectors{}, slots{};
  bool pad{}, numbered{};

  void clearLocal() {
    usages.clear();
    first.reset();
  }

  bool complete() const {
    return !first && usages.empty() && !depth && stack.empty() &&
           (!layout.fields.empty() || !layout.arrays.empty());
  }
};
} // namespace hid::descriptor
