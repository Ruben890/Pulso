#pragma once
#include "domain/model.hpp"
#include "output.hpp"
#include <memory>
#include <span>
Bytes descriptor(ControllerCapabilities, bool vibration = false);

class HidInput {
  std::array<uint8_t, 22> bytes{};
  bool wide{};

public:
  HidInput() = default;

  explicit HidInput(bool extended) : wide(extended) {}

  bool operator==(const HidInput &) const = default;

  size_t size() const { return wide ? 22 : 16; }

  uint8_t *data() { return bytes.data(); }

  uint8_t &operator[](size_t i) { return bytes[i]; }

  uint8_t operator[](size_t i) const { return bytes[i]; }

  operator std::span<const uint8_t>() const { return {bytes.data(), size()}; }
};

HidInput encode(ControllerState, int buttons = 16);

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
  int buttonCount = 16;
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
