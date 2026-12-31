#pragma once
#include "../dto/category_name.hpp"

namespace bluetooth::inventory {
inline constexpr char readMode[] = "r";
inline constexpr char command[] = "/usr/sbin/system_profiler -timeout 4 SPBluetoothDataType -json";
inline constexpr CategoryName categories[]{
    {"Gamepad", DeviceCategory::Gamepad},
    {"Joystick", DeviceCategory::Joystick},
    {"Game Controller", DeviceCategory::GameController},
};
inline constexpr char groups[] = "SPBluetoothDataType";
inline constexpr char connected[] = "device_connected";
inline constexpr char disconnected[] = "device_not_connected";
inline constexpr char minorType[] = "device_minorType";
inline constexpr char address[] = "device_address";
inline constexpr char vendor[] = "device_vendorID";
inline constexpr char product[] = "device_productID";
inline constexpr char pairedPrefix[] = "paired-";
inline constexpr char medium[] = "bluetooth";
inline constexpr char paired[] = "Paired";
inline constexpr char hexPrefix[] = "0x";
} // namespace bluetooth::inventory
