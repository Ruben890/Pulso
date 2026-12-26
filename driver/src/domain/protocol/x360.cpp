#include "adapter.hpp"

namespace {
struct Xbox final : Adapter {
  Protocol kind() const override { return Protocol::X360; }

  bool match(const Interface &i) const override {
    return i.cls == 255 && i.sub == 93 && i.proto == 1 && i.in && i.size >= 20;
  }

  ControllerCapabilities capabilities() const override { return {11, 4, 2, 2, true, Evidence::Pending}; }

  ControllerOutputReport rumble(uint8_t left, uint8_t right) const override {
    return {{0, 8, 0, left, right, 0, 0, 0}};
  }

  ControllerOutputReport led(uint8_t command) const override {
    if (command > 15)
      return {};
    return {{1, 3, command}};
  }

  std::optional<ControllerState> parse(std::span<const uint8_t> b) const override {
    if (b.size() != 20 || b[0] != 0 || b[1] != 20)
      return {};
    ControllerState s;
    s.hat = direction(b[2]);
    s.buttons = (b[3] >> 4) | ((b[3] & 3) << 4) | (b[2] & 192) | ((b[2] & 16) << 5) | ((b[2] & 32) << 3) |
                ((b[3] & 4) << 8);
    for (int j = 0; j < 2; j++)
      s.triggers[j] = b[j + 4] * 1023 / 255;
    for (int j = 0; j < 4; j++)
      s.axes[j] = word(b, 6 + j * 2);
    return s;
  }
};
} // namespace

const Adapter &xbox360() {
  static Xbox a;
  return a;
}
