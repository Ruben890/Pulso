#include "domain/protocol/sony.hpp"
#include <cassert>

void sonyTests() {
  using namespace sony;
  static_assert(family(0x054c, 0x0df2) == Family::DualSenseEdge);
  static_assert(family(1, 0x05c4) == Family::Other);
  Bytes legacy(49);
  legacy[0] = 1;
  legacy[2] = 0x30;
  legacy[3] = 64;
  legacy[18] = 255;
  auto third = decode(family(0x054c, 0x0268), Link::USB, legacy);
  assert(third && !third->extended && third->input.hat == 1 && third->input.buttons == 1 &&
         third->input.triggers[0] == 1023);
  for (size_t i = 0; i < legacy.size(); i++)
    assert(!dualShock3(std::span(legacy).first(i)));
  Bytes edge(64);
  edge[0] = 1;
  edge[10] = 0xf7;
  auto buttons = decode(family(0x054c, 0x0df2), Link::USB, edge);
  assert(buttons && buttons->input.buttons == (127u << 10));
  auto standard = decode(family(0x054c, 0x0ce6), Link::USB, edge);
  assert(standard && standard->input.buttons == (7u << 10));
  for (unsigned bit = 4; bit < 8; ++bit) {
    edge[10] = uint8_t(1u << bit);
    auto paddle = decode(Family::DualSenseEdge, Link::USB, edge);
    assert(paddle && paddle->input.buttons == (1u << (bit + 9)));
  }
  Bytes ds4{17, 128, 0, 128, 128, 128, 128, 40, 0, 0, 255, 0};
  Bytes ds5{49, 0, 128, 128, 128, 128, 255, 0, 0, 40};
  ds4.resize(74);
  ds4.insert(ds4.end(), {21, 142, 255, 245});
  ds5.resize(74);
  ds5.insert(ds5.end(), {214, 254, 40, 29});
  for (auto model : {Family::DualShock4, Family::DualSense, Family::DualSenseEdge}) {
    auto report = model == Family::DualShock4 ? ds4 : ds5;
    auto state = bluetooth(model, report);
    assert(state && state->hat == 8 && state->buttons == 1 && state->triggers[0] == 1023);
    for (size_t n = 0; n < report.size(); ++n)
      assert(!bluetooth(model, {report.data(), n}));
    auto usb = Bytes(64);
    usb[0] = 1;
    bool ds4 = model == Family::DualShock4;
    usb[ds4 ? 5 : 8] = 8;
    usb[ds4 ? 13 : 16] = 0xff;
    usb[ds4 ? 14 : 17] = 0xff;
    usb[ds4 ? 19 : 22] = 42;
    usb[ds4 ? 30 : 53] = 5;
    if (ds4)
      usb[33] = 1;
    auto pos = ds4 ? 35 : 33;
    usb[pos] = 3;
    usb[pos + 1] = 1;
    usb[pos + 2] = 0x21;
    usb[pos + 3] = 3;
    usb[pos + 4] = 128;
    auto reading = decode(model, Link::USB, usb);
    assert(reading && reading->extended && reading->gyro[0] == -1 && reading->acceleration[0] == 42);
    assert(reading->battery == 55 && reading->contacts[0].active && !reading->contacts[1].active);
    assert(reading->contacts[0].x == 257 && reading->contacts[0].y == 50);
    assert(!bluetooth(model, usb));
    usb[ds4 ? 30 : 53] = 0xff;
    assert(!decode(model, Link::USB, usb)->battery);
    usb.pop_back();
    assert(!decode(model, Link::USB, usb));
    report[7] ^= 1;
    assert(!bluetooth(model, report));
  }
  assert(!bluetooth(Family::DualShock4, ds5));
  assert(!bluetooth(Family::DualSense, ds4));
  assert(bluetooth(Family::DualSense, Bytes{1, 0, 0, 255, 255, 8, 0, 0, 0, 0}));
}
