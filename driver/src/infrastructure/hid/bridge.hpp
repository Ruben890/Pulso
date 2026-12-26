#pragma once
#include "domain/model.hpp"
#include <IOKit/hidsystem/IOHIDUserDevice.h>
Bytes descriptor(ControllerCapabilities);
Bytes encode(ControllerState);

struct Publisher {
  IOHIDUserDeviceRef device{};
  Publisher() = default;
  Publisher(const Publisher &) = delete;
  ~Publisher();
  void start(const ControllerIdentity &, ControllerCapabilities);
  void send(ControllerState);
};
