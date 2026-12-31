#pragma once
#include <cstddef>
#include <cstdint>

namespace hid::descriptor::limits {
inline constexpr std::size_t maxBytes = 65535;
inline constexpr unsigned maxBits = 65536;
inline constexpr unsigned maxWidth = 32;
inline constexpr unsigned maxEntries = 1024;
inline constexpr unsigned maxDepth = 32;
inline constexpr unsigned maxPage = 65535;
inline constexpr unsigned reportIds = 256;
inline constexpr uint8_t longPrefix = 0xfe;
inline constexpr uint8_t typeMask = 0x0c;
inline constexpr uint8_t tagMask = 0xfc;
inline constexpr uint32_t application = 1;
inline constexpr uint32_t joystick = 0x10004;
inline constexpr uint32_t gamepad = 0x10005;
inline constexpr uint32_t buttonPage = 9;
inline constexpr uint32_t firstAxis = 0x10030;
inline constexpr uint32_t lastAxis = 0x10038;
inline constexpr uint32_t hat = 0x10039;
inline constexpr uint32_t constant = 1;
inline constexpr uint32_t variable = 2;
inline constexpr uint32_t relative = 4;
inline constexpr uint32_t nullState = 64;
} // namespace hid::descriptor::limits
