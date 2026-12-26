#pragma once
#include "domain/model.hpp"
#include "output.hpp"
#include <IOKit/hidsystem/IOHIDUserDevice.h>
#include <memory>
Bytes descriptor(ControllerCapabilities, bool vibration = false);
using HidInput = std::array<uint8_t, 16>;
HidInput encode(ControllerState);

class Publisher {
  IOHIDUserDeviceRef device{};
  std::shared_ptr<hid::OutputRouter> router;

public:
  Publisher() = default;
  Publisher(const Publisher &) = delete;
  Publisher &operator=(const Publisher &) = delete;
  ~Publisher();

  bool active() const noexcept { return device != nullptr; }

  void stop() noexcept;
  void start(const ControllerIdentity &, ControllerCapabilities, bool vibration = false);

  std::optional<hid::Vibration> take() { return router ? router->take() : std::nullopt; }

  void send(ControllerState);
};
