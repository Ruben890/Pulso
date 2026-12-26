#pragma once
#include "infrastructure/json/json.hpp"
#include <string_view>

namespace bluetooth {
Json disconnected(std::string_view report);
Json systemInventory();
} // namespace bluetooth
