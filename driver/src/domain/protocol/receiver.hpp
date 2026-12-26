#pragma once
#include "adapter.hpp"

namespace xboxreceiver {
inline std::optional<unsigned> slot(const ControllerIdentity &id, const Interface &port) {
  if (id.vid != 0x045e || (id.pid != 0x0719 && id.pid != 0x0291 && id.pid != 0x02a9) || port.cls != 255 ||
      port.sub != 93 || port.proto != 129 || port.alt || port.number < 0 || port.number > 6 ||
      port.number % 2 || port.size != 32 || port.in != 0x81 + port.number || port.out != 1 + port.number)
    return {};
  return unsigned(port.number / 2);
}

inline constexpr std::array<uint8_t, 12> inquiry{8, 0, 15, 192};
inline constexpr std::array<uint8_t, 12> capabilities{0, 0, 2, 128};

struct Slot {
  enum class Event { Ignored, Connected, Disconnected, RequestCapabilities, Input, Battery, Capabilities };
  bool present{}, queried{}, feedback{}, rumble{};
  ControllerState state{};
  std::optional<unsigned> battery;

  using Command = std::array<uint8_t, 12>;

  std::optional<Command> motors(unsigned low, unsigned high) const {
    if (!present || !rumble || low > 100 || high > 100)
      return {};
    auto strength = [](unsigned value) { return uint8_t((value * 255 + 50) / 100); };
    return Command{0, 1, 15, 192, 0, strength(low), strength(high)};
  }

  std::optional<Command> led(unsigned index) const {
    if (!present || !queried || index >= 4)
      return {};
    return Command{0, 0, 8, uint8_t(0x46 + index)};
  }

  Event consume(std::span<const uint8_t> bytes) {
    if (bytes.size() == 2 && bytes[0] == 8) {
      bool connected = bytes[1] & 128;
      if (connected == present)
        return Event::Ignored;
      *this = {};
      present = connected;
      return present ? Event::Connected : Event::Disconnected;
    }
    if (!present || bytes.size() != 29 || bytes[0])
      return Event::Ignored;
    if (bytes[1] == 15 && !bytes[2] && bytes[3] == 240 && !queried) {
      battery = (bytes[17] * 100u + 127) / 255;
      feedback = bytes[25] & 128;
      queried = true;
      return Event::RequestCapabilities;
    }
    if (!bytes[1] && !bytes[2] && bytes[3] == 0x13) {
      battery = (bytes[4] * 100u + 127) / 255;
      return Event::Battery;
    }
    if (bytes[1] == 5 && bytes[5] == 18 && queried) {
      rumble = feedback && (bytes[18] || bytes[19]);
      return Event::Capabilities;
    }
    if (bytes[1] != 1)
      return Event::Ignored;
    auto decoded = xbox360().parse(bytes.subspan(4, 20));
    if (!decoded)
      return Event::Ignored;
    state = *decoded;
    return Event::Input;
  }
};
} // namespace xboxreceiver
