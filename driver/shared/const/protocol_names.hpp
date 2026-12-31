#pragma once
#include "../../src/domain/enum/protocol.hpp"
#include <stdexcept>
#include <string_view>

namespace protocolNames {
struct ProtocolEntry {
  Protocol protocol;
  std::string_view name;
};

inline constexpr ProtocolEntry protocols[]{
    {Protocol::Unknown, "Unknown"},       {Protocol::Gip, "GIP"},
    {Protocol::X360, "Xbox360"},          {Protocol::Gamepad, "HID Gamepad"},
    {Protocol::Joystick, "HID Joystick"},
};

inline constexpr char invalidProtocol[] = "Invalid protocol";

constexpr const char *encode(Protocol protocol) {
  for (const auto &entry : protocols)
    if (entry.protocol == protocol)
      return entry.name.data();
  throw std::out_of_range(invalidProtocol);
}

constexpr Protocol decode(std::string_view name) {
  for (const auto &entry : protocols)
    if (entry.name == name)
      return entry.protocol;
  return Protocol::Unknown;
}
} // namespace protocolNames
