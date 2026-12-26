#include "domain/protocol/adapter.hpp"
#include "features/profiles/profiles.hpp"
#include "infrastructure/hid/bridge.hpp"
#include <cassert>

namespace {
using Axes = std::array<int16_t, 4>;

void verify(const ControllerConfiguration &config, Axes raw, Axes expected) {
  Bytes packet(36);
  packet[0] = 0x20;
  packet[3] = 32;
  for (size_t i = 0; i < raw.size(); i++) {
    auto v = uint16_t(raw[i]);
    packet[10 + i * 2] = v;
    packet[11 + i * 2] = v >> 8;
  }
  auto input = gip().parse(packet);
  assert(input);
  auto state = calibrated(*input, config);
  assert(state.axes == expected);
  auto report = encode(state);
  for (size_t i = 0; i < expected.size(); i++) {
    int value = expected[i];
    if (i % 2)
      value = -std::max(value, -32767);
    assert(word(report, 4 + i * 2) == uint16_t(value));
  }
}
} // namespace

void stickTests() {
  Profiles profiles;
  auto config = profiles.settings.at({8406, 8204});
  verify(config, {1025, -446, -3350, -1681}, {});
  verify(config, {32767, -32768, 920, 1416}, {32767, -32768, 0, 0});
  verify(config, {1339, 0, -20000, 24000}, {0, 0, -20000, 24000});
  verify(config, {3100, 3100, 3100, 3100}, {479, 479, 0, 0});
  verify(config, {-32768, -32768, 32767, 32767}, {-32768, -32768, 32767, 32767});
  verify({}, {100, 200, 300, 400}, {100, 200, 300, 400});
}
