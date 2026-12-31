#pragma once
#include "../dto/virtual_profile.hpp"

namespace catalog {
inline constexpr ProfileEntry routes[]{{"Automatic", VirtualProfile::Automatic},
                                       {"GenericHID", VirtualProfile::GenericHID},
                                       {"NativePassthrough", VirtualProfile::NativePassthrough},
                                       {"MonitorOnly", VirtualProfile::MonitorOnly},
                                       {"CompatibilityAdapter", VirtualProfile::CompatibilityAdapter}};
inline constexpr std::string_view usb = "USB";
inline constexpr std::string_view pending = "pending";
inline constexpr std::string_view fixture = "fixture";
} // namespace catalog
