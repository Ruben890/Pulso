#pragma once
#include <cstdint>
#include <optional>
#include <string_view>

namespace wireless {
enum class Link { Other, ClassicOrUnspecified, LowEnergy };

constexpr Link transport(std::string_view value) {
  if (value == "BluetoothLowEnergy" || value == "Bluetooth Low Energy" || value == "Bluetooth LE")
    return Link::LowEnergy;
  if (value == "Bluetooth")
    return Link::ClassicOrUnspecified;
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

constexpr std::optional<int> battery(int percent) {
  if (percent < 0 || percent > 100)
    return {};
  return percent;
}
} // namespace wireless
