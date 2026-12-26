#pragma once
#include "hid_descriptor.hpp"
#include "sony.hpp"

namespace sony {
struct Frame {
  std::array<uint8_t, 78> bytes{};
  size_t length{};
};

struct Output {
  Family model;
  Link link;
  uint8_t id;
  size_t length;

  static std::optional<Output> detect(int vid, int pid, Link link, const hid::Layout &layout) {
    const auto model = family(vid, pid);
    if (model != Family::DualShock4 && model != Family::DualSense)
      return {};
    const bool ds4 = model == Family::DualShock4;
    const bool bt = link == Link::Bluetooth;
    const uint8_t id = bt ? (ds4 ? 17 : 49) : (ds4 ? 5 : 2);
    const size_t length = bt ? 78 : (ds4 ? 32 : 48);
    if (layout.outputBits[id] != (length - 1) * 8 || layout.bits[bt ? id : 1] != (bt ? 616u : 504u))
      return {};
    return Output{model, link, id, length};
  }

  std::optional<Frame> motors(unsigned low, unsigned high) const {
    if (low > 100 || high > 100)
      return {};
    Frame result;
    auto &bytes = result.bytes;
    const bool bt = link == Link::Bluetooth;
    const bool ds4 = model == Family::DualShock4;
    if ((!ds4 && model != Family::DualSense) || length != (bt ? 78u : (ds4 ? 32u : 48u)))
      return {};
    result.length = length;
    bytes[0] = id;
    if (bt) {
      if (ds4)
        bytes[1] = 0xc0;
      else
        bytes[2] = 0x10;
    }
    const size_t flags = bt ? 3 : 1;
    const size_t channel = flags + (ds4 ? 3 : 2);
    if (ds4)
      bytes[flags] = 1;
    else if (low || high)
      bytes[flags] = 3;
    auto level = [ds4](unsigned value) {
      auto scaled = (value * 255 + 50) / 100;
      return uint8_t(ds4 ? scaled : scaled / 2);
    };
    bytes[channel] = level(high);
    bytes[channel + 1] = level(low);
    if (bt) {
      auto crc = reportCRC(0xa2, std::span(bytes).first(74));
      for (unsigned i = 0; i < 4; ++i)
        bytes[74 + i] = uint8_t(crc >> (8 * i));
    }
    return result;
  }
};
} // namespace sony
