#pragma once
#include <chrono>
#include <string_view>

namespace live::contract {
inline constexpr std::size_t tokenLength = 36;
inline constexpr std::string_view alphabet = "0123456789ABCDEF-";
inline constexpr char directoryPrefix[] = "/private/tmp/pulso-live-";
inline constexpr char settings[] = "settings";
inline constexpr std::string_view terminator = "\nEND";
inline constexpr std::size_t bufferSize = 5200;
inline constexpr auto interval = std::chrono::milliseconds(250);
} // namespace live::contract
