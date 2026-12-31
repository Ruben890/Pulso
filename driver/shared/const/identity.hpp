#pragma once
#include <string_view>

namespace identityFormat {
inline constexpr char separator = '-';
inline constexpr char bluetooth[] = "bt-";
inline constexpr char bluetoothPort[] = "bt-bt-";
inline constexpr std::string_view digits = "0123456789";
inline constexpr std::string_view hex = "0123456789abcdef";
inline constexpr char port[] = "port-";
inline constexpr std::size_t maxDigits = 20;
inline constexpr std::size_t maxSerialBytes = 100;
} // namespace identityFormat
