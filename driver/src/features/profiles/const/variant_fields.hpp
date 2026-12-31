#pragma once
#include <array>
#include <string_view>

namespace catalog::field {
inline constexpr std::string_view manufacturer = "manufacturer";
inline constexpr std::string_view firmware = "firmware";
inline constexpr std::string_view interfaceClass = "interfaceClass";
inline constexpr std::string_view buttons = "buttons";
inline constexpr std::string_view inputReports = "inputReports";
inline constexpr std::string_view outputReports = "outputReports";
inline constexpr std::array<std::string_view, 8> flags{
    "battery", "motors", "triggerMotors", "adaptiveTriggers", "led", "gyro", "accelerometer", "touchpad"};
} // namespace catalog::field
