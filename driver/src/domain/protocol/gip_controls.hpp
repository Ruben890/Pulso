#pragma once
#include "gip_session.hpp"

namespace gipusb {
inline bool sharePressed(const ControllerIdentity &id, std::span<const uint8_t> bytes) {
  if (id.vid != 0x045e || id.pid != 0x0b12 || bytes.size() < 4 || bytes[0] != uint8_t(Command::Input) ||
      (bytes[1] & ~ackWanted) || bytes[3] + size_t{4} != bytes.size())
    return false;
  auto payload = bytes.subspan(4);
  switch (payload.size()) {
  case 32:
  case 40:
    return payload[14] & 1;
  case 44:
    return payload[18] & 1;
  default:
    return false;
  }
}
} // namespace gipusb
