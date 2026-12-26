#pragma once
#include "domain/model.hpp"

enum class VirtualProfile { Automatic, GenericHID, SDLCompatible, AppleGameControllerCompatible };
enum class HidRoute { Physical, Existing, Generic, Permission, Unavailable };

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
  case VirtualProfile::SDLCompatible:
  case VirtualProfile::AppleGameControllerCompatible:
    return HidRoute::Unavailable;
  }
  return HidRoute::Unavailable;
}
