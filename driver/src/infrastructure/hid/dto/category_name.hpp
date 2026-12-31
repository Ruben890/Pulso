#pragma once
#include "../enum/device_category.hpp"
#include <string_view>

namespace bluetooth {
struct CategoryName {
  std::string_view name;
  DeviceCategory category;
};
} // namespace bluetooth
