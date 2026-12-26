#include "domain/protocol/adapter.hpp"
#include "infrastructure/hid/bridge.hpp"
#include <cassert>

void hidTests() {
  auto a = descriptor(gip().capabilities()), b = descriptor(xbox360().capabilities());
  assert(a != b && a.back() == 192);
  ControllerState state;
  state.buttons = 1;
  state.axes[0] = 33;
  state.axes[1] = 256;
  state.triggers[1] = 1023;
  auto report = encode(calibrated(state, {{40}, {1, 0}}));
  assert(report.size() == 16 && report[0] == 1 && report[1] == 2 && report[3] == 8 && report[4] == 0 &&
         report[7] == 255 && report[14] == 255 && report[15] == 3);
  assert(state.buttons == 1 && state.axes[0] == 33);
}
