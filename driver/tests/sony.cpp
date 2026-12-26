#include "domain/protocol/sony.hpp"
#include <cassert>

void sonyTests() {
  using namespace sony;
  static_assert(family(0x054c, 0x0df2) == Family::DualSense);
  static_assert(family(1, 0x05c4) == Family::Other);
  Bytes ds4{17, 128, 0, 128, 128, 128, 128, 40, 0, 0, 255, 0};
  Bytes ds5{49, 0, 128, 128, 128, 128, 255, 0, 0, 40};
  ds4.resize(74);
  ds4.insert(ds4.end(), {21, 142, 255, 245});
  ds5.resize(74);
  ds5.insert(ds5.end(), {214, 254, 40, 29});
  for (auto model : {Family::DualShock4, Family::DualSense}) {
    auto report = model == Family::DualShock4 ? ds4 : ds5;
    auto state = bluetooth(model, report);
    assert(state && state->hat == 8 && state->buttons == 1 && state->triggers[0] == 1023);
    for (size_t n = 0; n < report.size(); ++n)
      assert(!bluetooth(model, {report.data(), n}));
    report[7] ^= 1;
    assert(!bluetooth(model, report));
  }
  assert(!bluetooth(Family::DualShock4, ds5));
  assert(!bluetooth(Family::DualSense, ds4));
  assert(bluetooth(Family::DualSense, Bytes{1, 0, 0, 255, 255, 8, 0, 0, 0, 0}));
}
