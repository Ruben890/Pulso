#pragma once

namespace usbTrace {
inline constexpr char calibrated[] = "UDC: %04x:%04x GIP input %02x calibrated (%d/1000)\n";
inline constexpr char unavailable[] = "UDC: calibration unavailable; original USB data retained\n";
} // namespace usbTrace
