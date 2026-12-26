#pragma once
#include "domain/model.hpp"
#include <IOKit/hidsystem/IOHIDUserDevice.h>
Bytes descriptor(ControllerCapabilities);
using HidInput = std::array<uint8_t, 16>;
HidInput encode(ControllerState);

class Publisher {
  IOHIDUserDeviceRef device{};

public:
  Publisher() = default;
  Publisher(const Publisher &) = delete;
  Publisher &operator=(const Publisher &) = delete;
  ~Publisher();

  bool active() const noexcept { return device != nullptr; }

  void stop() noexcept;
  void start(const ControllerIdentity &, ControllerCapabilities);
  void send(ControllerState);
};
