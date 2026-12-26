#pragma once
#include "domain/model.hpp"

enum class HidRoute { Physical, Existing, Generic, Monitor, Adapter, Permission, Unavailable };

inline HidRoute selectHidRoute(const ControllerDescriptor &controller, VirtualProfile profile, bool allowed) {
  if (controller.state == ControllerConnectionState::Native)
    return HidRoute::Physical;
  if (controller.state == ControllerConnectionState::Managed)
    return HidRoute::Existing;
  if (!controller.approved || controller.state != ControllerConnectionState::Unknown)
    return HidRoute::Unavailable;
  switch (profile) {
  case VirtualProfile::Automatic:
  case VirtualProfile::GenericHID:
    return allowed ? HidRoute::Generic : HidRoute::Permission;
  case VirtualProfile::MonitorOnly:
    return HidRoute::Monitor;
  case VirtualProfile::CompatibilityAdapter:
    return HidRoute::Adapter;
  case VirtualProfile::NativePassthrough:
  case VirtualProfile::SDLCompatible:
  case VirtualProfile::AppleGameControllerCompatible:
    return HidRoute::Unavailable;
  }
  return HidRoute::Unavailable;
}
