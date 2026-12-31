#include "../../compatibility/usb/udc.h"
#include "const/axisProbe.hpp"
#include "domain/protocol/adapter.hpp"
#include "features/profiles/profiles.hpp"
#include "infrastructure/hid/bridge.hpp"
#include "target.hpp"
#include <charconv>
#include <cstdio>
#include <iostream>
#include <string>
#include <string_view>

namespace {
bool parseInteger(std::string_view input, int &value) {
  if (input.empty())
    return false;
  const auto end = input.data() + input.size();
  const auto parsed = std::from_chars(input.data(), end, value);
  return parsed.ec == std::errc{} && parsed.ptr == end;
}
} // namespace

int main(int argc, char **argv) {
  if (argc != 4)
    return 2;
  int gain{}, start{}, end{};
  if (!parseInteger(argv[1], gain) || !parseInteger(argv[2], start) || !parseInteger(argv[3], end))
    return 2;
  Profiles profiles;
  auto target = diagnosticTarget();
  if (!target || !profiles.settings.contains({target->vendor, target->product})) {
    std::cerr << axisProbe::missingTarget;
    return 2;
  }
  auto base = profiles.settings.at({target->vendor, target->product}), fixed = base;
  fixed.calibration.leftYToRightXPermille = gain;
  std::string line;
  long long first = -1;
  int n = 0, left = 0, before = 0, after = 0, changed = 0;
  while (std::getline(std::cin, line)) {
    long long t;
    ControllerState raw;
    auto &a = raw.axes;
    if (std::sscanf(line.c_str(), axisProbe::usbInput, &t, &a[0], &a[1], &a[2], &a[3]) != 5)
      continue;
    if (first < 0)
      first = t;
    auto elapsed = (t - first) / 1000000;
    if (elapsed < start || elapsed >= end)
      continue;
    auto original = encode(calibrated(raw, base)), result = encode(calibrated(raw, fixed));
    Bytes packet(36, 0x35);
    packet[0] = 32;
    packet[1] = 0;
    packet[3] = 32;
    for (size_t i = 0; i < 4; ++i) {
      auto value = uint16_t(a[i]);
      packet[10 + 2 * i] = value;
      packet[11 + 2 * i] = value >> 8;
    }
    auto originalPacket = packet;
    const auto &radii = base.calibration.stickRadii;
    udc_input_filter filter{0x81, gain, radii[0], radii[1], {}, 0, {}, {}};
    udc_correct(&filter, packet.data(), packet.size());
    auto parsed = gip().parse(packet);
    if (!parsed || parsed->axes != calibrated(raw, fixed).axes)
      return 4;
    for (size_t i = 0; i < packet.size(); ++i)
      if ((i < 10 || i >= 18) && packet[i] != originalPacket[i])
        return 5;
    auto active = [](const HidInput &b, int index) { return word(b, index) || word(b, index + 2); };
    n++;
    left += active(result, 4);
    before += active(original, 8);
    after += active(result, 8);
    changed += original != result;
    if (word(original, 4) != word(result, 4) || word(original, 6) != word(result, 6))
      return 3;
  }
  std::cout << axisProbe::reports << n << axisProbe::left << left << axisProbe::rightBefore << before
            << axisProbe::rightAfter << after << axisProbe::changed << changed << '\n';
  return n ? 0 : 1;
}
