#pragma once

namespace pulso::serviceErrors {
inline constexpr char cannotInspectHidAuthorization[] = "Cannot inspect HID authorization";
inline constexpr char missingPermission[] =
    "Missing com.apple.developer.hid.virtual.device. USB left untouched.";
} // namespace pulso::serviceErrors
