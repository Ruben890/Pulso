#include "../compatibility/usb/udc.h"
#include "domain/protocol/adapter.hpp"
#include <cassert>

void triggerIsolationTests() {
  udc_input_filter filter{0x81, 0, 0, 0, {}, 1, {}, {3, 100, 35, 2, 85, 165}};
  for (int n = 0; n < 10; n++)
    filter.mapping[n] = n;
  filter.trigger_curve[6] = 31;
  ControllerConfiguration config;
  config.calibration.triggerCurve[6] = 31;
  ControllerState raw;
  raw.triggers = {1023, 302};
  assert(calibrated(raw, config).triggers[1] == 0);
  raw.triggers = {1023, 1023};
  assert(calibrated(raw, config).triggers == raw.triggers);
  for (int side : {0, 1}) {
    for (int raw = 0; raw <= 1023; ++raw) {
      Bytes packet(36);
      packet[0] = 0x20;
      packet[3] = 32;
      packet[6 + 2 * side] = raw & 255;
      packet[7 + 2 * side] = raw >> 8;
      udc_correct(&filter, packet.data(), packet.size());
      auto result = gip().parse(packet);
      assert(result && result->triggers[1 - side] == 0);
      if (raw == 1023)
        assert(result->triggers[side] == 1023);
    }
  }
}
