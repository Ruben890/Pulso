#pragma once
#include "../../shared/const/bluetooth.hpp"
#include <cstdint>
#include <optional>
#include <string_view>

namespace wireless {
constexpr Link transport(std::string_view value) {
  for (const auto &entry : catalog::transports)
    if (value == entry.name)
      return entry.link;
  return Link::Other;
}

constexpr bool controllerClass(uint32_t device) {
  constexpr auto peripheral = 5u, joystick = 1u, gamepad = 2u;
  const auto minor = (device >> 2) & 63;
  return ((device >> 8) & 31) == peripheral && (minor == joystick || minor == gamepad);
}

constexpr bool controllerAppearance(uint16_t value) {
  constexpr uint16_t joystick = 0x03c3, gamepad = 0x03c4;
  return value == joystick || value == gamepad;
}

constexpr std::optional<ControllerModel> advertisedModel(bool hidService, std::string_view name) {
  if (!hidService)
    return std::nullopt;
  for (const auto &entry : catalog::controllers)
    if (name == entry.name)
      return entry.model;
  return std::nullopt;
}

constexpr bool advertisedController(bool hidService, std::string_view name) {
  return advertisedModel(hidService, name).has_value();
}

constexpr std::optional<int> battery(int percent) {
  if (percent < 0 || percent > 100)
    return {};
  return percent;
}
} // namespace wireless
