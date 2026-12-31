#pragma once
#include "domain/model.hpp"
#include <string_view>

namespace catalog {
struct ProfileEntry {
  std::string_view name;
  VirtualProfile route;
};
} // namespace catalog
