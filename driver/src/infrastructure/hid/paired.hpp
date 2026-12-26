#pragma once
#include "infrastructure/json/json.hpp"
#include <string_view>

namespace bluetooth {
Json disconnected(std::string_view report, bool includeConnected = false);
Json systemInventory(bool includeConnected = false);
} // namespace bluetooth
