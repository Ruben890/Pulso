#include "domain/protocol/sony_output.hpp"
#include <cassert>

void sonyOutputTests() {
  using namespace sony;
  hid::Layout layout;
  assert(!Output::detect(0x054c, 0x0ce6, Link::Bluetooth, layout));
  for (auto pid : {0x05c4, 0x09cc, 0x0ce6, 0x0df2}) {
    const bool ds4 = family(0x054c, pid) == Family::DualShock4;
    const unsigned id = ds4 ? 17 : 49;
    layout.bits[id] = layout.outputBits[id] = 616;
    layout.bits[1] = 504;
    layout.outputBits[ds4 ? 5 : 2] = ds4 ? 248 : 376;
    assert(!Output::detect(1, pid, Link::Bluetooth, layout));
    auto wired = Output::detect(0x054c, pid, Link::USB, layout);
    assert(wired && wired->motors(25, 20)->length == (ds4 ? 32 : 48));
    auto wireless = Output::detect(0x054c, pid, Link::Bluetooth, layout);
    assert(wireless && !wireless->motors(101, 0));
    auto frame = wireless->motors(25, 20);
    assert(frame && frame->length == 78 && frame->bytes[0] == id);
    auto crc = ds4 ? 0x32b155f2u : 0x712021d4u;
    for (unsigned i = 0; i < 4; ++i)
      assert(frame->bytes[74 + i] == uint8_t(crc >> (8 * i)));
    auto neutral = wireless->motors(0, 0);
    assert(neutral && neutral->bytes[3] == (ds4 ? 1 : 0));
    for (size_t i = 4; i < 74; ++i)
      assert(!neutral->bytes[i]);
  }
  assert(!Output::detect(0x054c, 0x0268, Link::USB, layout));
}
