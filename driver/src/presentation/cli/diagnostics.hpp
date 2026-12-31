#pragma once
#include "../../../shared/const/json/device.hpp"
#include "../../../shared/const/json/diagnostic.hpp"
#include "../../../shared/const/layout.hpp"
#include "../../../shared/const/protocol_names.hpp"
#include "const/diagnostics.hpp"
#include "features/service/access.hpp"
#include "infrastructure/usb/discovery.hpp"

namespace diagnostics {
inline Json permissions() {
  auto result = object();
  try {
    requireVirtualHid();
    put(result, jsonFields::diagnostic::virtualHidEntitlement, diagnosticText::present);
  } catch (const MissingHIDPermission &) {
    put(result, jsonFields::diagnostic::virtualHidEntitlement, diagnosticText::absent);
  }
  put(result, jsonFields::diagnostic::scope, pulso::layout::controller);
  return result;
}

inline Json summary(const Profiles &profiles, const Inventory &inventory) {
  auto result = object();
  put(result, jsonFields::diagnostic::schema, 1);
  put(result, jsonFields::diagnostic::permissions, permissions());
  put(result, jsonFields::diagnostic::enabledProfiles, int(profiles.enabled.size()));
  auto devices = array();
  auto add = [&](int vendor, int product, Protocol protocol, const char *transport) {
    auto entry = object();
    put(entry, jsonFields::device::vid, vendor);
    put(entry, jsonFields::device::pid, product);
    put(entry, jsonFields::device::transport, transport);
    put(entry, jsonFields::device::protocol, protocolNames::encode(protocol));
    append(devices, entry);
  };
  for (const auto &device : inventory.devices) {
    const auto &d = device.d;
    if (d.protocol != Protocol::Unknown)
      add(d.identity.vid, d.identity.pid, d.protocol, diagnosticText::usb);
  }
  int published = 0;
  for (const auto &pad : inventory.native.pads) {
    if (pad.published)
      ++published;
    else if (pad.bluetooth)
      add(pad.vid, pad.pid, pad.kind, diagnosticText::bluetooth);
  }
  put(result, jsonFields::diagnostic::observedInterfaces, devices);
  put(result, jsonFields::device::published, published);
  return result;
}
} // namespace diagnostics
