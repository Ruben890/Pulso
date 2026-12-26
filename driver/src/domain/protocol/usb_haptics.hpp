#pragma once
#include "adapter.hpp"
#include "domain/haptics.hpp"

namespace haptics {
inline Capabilities usbCapabilities(const ControllerDescriptor &d) {
  if (!d.approved || d.state != ControllerConnectionState::Unknown ||
      d.profile == VirtualProfile::MonitorOnly || d.profile == VirtualProfile::NativePassthrough ||
      !d.port.out || (d.port.out & 128) || !(d.port.in & 128))
    return {};
  const auto &id = d.identity;
  if (d.protocol == Protocol::Gip && gip().match(d.port)) {
    if (id.vid == 0x20d6 && id.pid == 0x200c)
      return {true, false};
    if (id.vid == 0x045e && id.pid == 0x0b12)
      return {true, true};
  }
  if (d.protocol == Protocol::X360 && xbox360().match(d.port) && id.vid == 0x045e && id.pid == 0x028e)
    return {true, false};
  return {};
}
} // namespace haptics
