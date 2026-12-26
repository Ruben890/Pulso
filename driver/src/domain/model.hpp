#pragma once
#include <array>
#include <cstdint>
#include <string>
#include <vector>
using Bytes = std::vector<uint8_t>;
enum class Protocol { Unknown, Gip, X360, Gamepad, Joystick };
constexpr std::array names{"Unknown", "GIP", "Xbox360", "HID Gamepad", "HID Joystick"};
enum class ControllerConnectionState { Unknown, Native, Managed, Unsupported, Permission, Busy };
enum class VirtualProfile {
  Automatic,
  GenericHID,
  NativePassthrough,
  MonitorOnly,
  CompatibilityAdapter,
  SDLCompatible,
  AppleGameControllerCompatible
};
enum class Evidence { Unknown, Detected, Supported, Unsupported, Simulated, Pending };

struct ControllerIdentity {
  int vid{}, pid{};
  std::string id, manufacturer, product, serial;
};

struct ControllerCapabilities {
  int buttons{}, axes{}, sticks{}, triggers{};
  bool hat{};
  Evidence evidence{};
};

struct ControllerCalibration {
  bool operator==(const ControllerCalibration &) const = default;

  int deadzone{};
  std::array<int, 2> stickRadii{};
  int leftYToRightXPermille{};
  std::array<uint8_t, 8> travel{};
  std::array<uint8_t, 7> triggerCurve{0, 100, 100, 0, 100, 100};
};

struct ControllerConfiguration {
  bool operator==(const ControllerConfiguration &) const = default;

  ControllerCalibration calibration;
  Bytes buttonMap;
  uint8_t motorPower = 100;
};

struct ControllerState {
  uint64_t buttons{};
  uint8_t hat = 8;
  std::array<int16_t, 4> axes{};
  std::array<uint16_t, 2> triggers{};
};

struct ControllerInputReport {
  Bytes data;
};

struct ControllerOutputReport {
  Bytes data;
};

struct Interface {
  int config, number, alt, cls, sub, proto;
  uint8_t in{}, out{};
  int size{};
};

struct ControllerDescriptor {
  ControllerIdentity identity;
  Interface port{};
  Protocol protocol{};
  ControllerConnectionState state{};
  bool approved{};
  ControllerConfiguration config;
  VirtualProfile profile = VirtualProfile::Automatic;
};

ControllerState calibrated(ControllerState, const ControllerConfiguration &);
