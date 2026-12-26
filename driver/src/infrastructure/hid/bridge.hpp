#pragma once
#include "domain/model.hpp"
#include "output.hpp"
#include <memory>
Bytes descriptor(ControllerCapabilities, bool vibration = false);
using HidInput = std::array<uint8_t, 16>;
HidInput encode(ControllerState);

class HidSink {
public:
  virtual ~HidSink() = default;

  virtual void write(HidInput report) = 0;
};

class Publisher {
public:
  using Open = std::unique_ptr<HidSink> (*)(const ControllerIdentity &, const Bytes &,
                                            std::shared_ptr<hid::OutputRouter>);

private:
  Open open;
  std::unique_ptr<HidSink> device;
  std::shared_ptr<hid::OutputRouter> router;

public:
  Publisher();

  explicit Publisher(Open factory) : open(factory) {}

  Publisher(const Publisher &) = delete;
  Publisher &operator=(const Publisher &) = delete;
  ~Publisher();

  bool active() const noexcept { return device != nullptr; }

  void stop() noexcept;
  void start(const ControllerIdentity &, ControllerCapabilities, bool vibration = false);

  std::optional<hid::Vibration> take() { return router ? router->take() : std::nullopt; }

  void send(ControllerState);
};
