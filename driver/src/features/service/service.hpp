#pragma once
#include "features/profiles/profiles.hpp"

inline bool eligibleForService(const Profiles &profiles, const ControllerDescriptor &device) {
  return profiles.allows(device) &&
         (device.profile == VirtualProfile::Automatic || device.profile == VirtualProfile::GenericHID);
}

void serve();
