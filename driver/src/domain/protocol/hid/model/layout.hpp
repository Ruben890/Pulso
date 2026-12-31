#pragma once
#include "../selector_array.hpp"
#include "domain/model.hpp"

namespace hid {
struct Layout {
  std::vector<SelectorArray> arrays;
  std::array<unsigned, descriptor::limits::reportIds> outputBits{}, featureBits{};
  std::vector<Field> fields;
  std::array<unsigned, descriptor::limits::reportIds> bits{};
  ControllerCapabilities capabilities{};
};
} // namespace hid
