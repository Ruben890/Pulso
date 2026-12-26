#pragma once
#include "features/service/access.hpp"
#include "infrastructure/usb/discovery.hpp"

namespace diagnostics {
inline Json permissions() {
  auto result = object();
  try {
    requireVirtualHid();
    put(result, "virtualHidEntitlement", "present");
  } catch (const MissingHIDPermission &) {
    put(result, "virtualHidEntitlement", "absent");
  }
  put(result, "scope", "controllerctl");
  return result;
}

inline Json summary(const Profiles &profiles, const Inventory &inventory) {
  auto result = object();
  put(result, "schema", 1);
  put(result, "permissions", permissions());
  put(result, "enabledProfiles", int(profiles.enabled.size()));
  auto devices = array();
  auto add = [&](int vendor, int product, Protocol protocol, const char *transport) {
    auto entry = object();
    put(entry, "vid", vendor);
    put(entry, "pid", product);
    put(entry, "transport", transport);
    put(entry, "protocol", names.at(size_t(protocol)));
    append(devices, entry);
  };
  for (const auto &device : inventory.devices) {
    const auto &d = device.d;
    if (d.protocol != Protocol::Unknown)
      add(d.identity.vid, d.identity.pid, d.protocol, "USB");
  }
  int published = 0;
  for (const auto &pad : inventory.native.pads) {
    if (pad.published)
      ++published;
    else if (pad.bluetooth)
      add(pad.vid, pad.pid, pad.kind, "Bluetooth");
  }
  put(result, "observedInterfaces", devices);
  put(result, "published", published);
  return result;
}
} // namespace diagnostics
