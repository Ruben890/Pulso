#pragma once
#include <cstdint>

namespace gipusb {
enum class Command : uint8_t {
  Ack = 1,
  Announce = 2,
  Identify = 4,
  Power = 5,
  Guide = 7,
  Rumble = 9,
  Led = 10,
  Input = 32
};

enum class Stage {
  Disconnected,
  Discovered,
  TransportReady,
  Initializing,
  Negotiating,
  InputActive,
  Recovering,
  Failed
};
} // namespace gipusb
