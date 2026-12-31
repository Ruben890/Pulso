#pragma once

namespace gipusb {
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
