#pragma once
#include "../../src/domain/enum/protocol.hpp"
#include <array>
#include <string_view>

namespace protocolNames {
inline constexpr std::array values{"Unknown", "GIP", "Xbox360", "HID Gamepad", "HID Joystick"};

constexpr const char *encode(Protocol protocol) { return values.at(static_cast<std::size_t>(protocol)); }

constexpr Protocol decode(std::string_view name) {
  for (std::size_t index = 0; index < values.size(); ++index)
    if (name == values[index])
      return static_cast<Protocol>(index);
  return Protocol::Unknown;
}
} // namespace protocolNames
