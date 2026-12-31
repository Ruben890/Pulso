#include "../shared/const/protocol_names.hpp"

namespace {
constexpr bool matches(Protocol protocol, std::string_view name) {
  return protocolNames::encode(protocol) == name && protocolNames::decode(name) == protocol;
}

static_assert(matches(Protocol::Joystick, "HID Joystick"));
static_assert(matches(Protocol::Gip, "GIP"));
static_assert(matches(Protocol::Unknown, "Unknown"));
static_assert(matches(Protocol::Gamepad, "HID Gamepad"));
static_assert(matches(Protocol::X360, "Xbox360"));
static_assert(protocolNames::decode("unsupported") == Protocol::Unknown);
} // namespace
