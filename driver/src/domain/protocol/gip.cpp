#include "gip_session.hpp"

namespace {
struct Gip final : Adapter {
  Protocol kind() const override { return Protocol::Gip; }

  bool match(const Interface &i) const override {
    return i.cls == 255 && i.sub == 0x47 && i.proto == 0xd0 && i.in && i.out && i.size >= 18;
  }

  ControllerOutputReport initialize() const override { return {{0x05, 0x20, 1, 1, 0}}; }

  ControllerCapabilities capabilities() const override { return {10, 4, 2, 2, true, Evidence::Pending}; }

  std::optional<ControllerState> parse(std::span<const uint8_t> b) const override {
    if (b.size() < 18 || b[0] != uint8_t(gipusb::Command::Input) || (b[1] & ~gipusb::ackWanted) ||
        b[3] >= 128 || b[3] < 14 || b.size() != size_t(b[3]) + 4)
      return {};
    ControllerState s;
    s.buttons = (b[4] >> 4) | (b[5] & 240) | ((b[4] & 12) << 6);
    s.hat = direction(b[5]);
    for (int j = 0; j < 2; j++)
      s.triggers[j] = std::min<uint16_t>(1023, word(b, 6 + j * 2));
    for (int j = 0; j < 4; j++)
      s.axes[j] = word(b, 10 + j * 2);
    return s;
  }
};
} // namespace

const Adapter &gip() {
  static Gip a;
  return a;
}
