#include "domain/protocol/xbox_ble.hpp"
#include <cassert>

void bluetoothTests() {
  static_assert(xboxble::supportsPulse(0x45e, 0xb13, true, false, 64));
  static_assert(!xboxble::supportsPulse(0x45e, 0xb13, true, true, 64));
  static_assert(!xboxble::supportsPulse(0x45e, 0xb13, false, false, 64));
  static_assert(!xboxble::supportsPulse(0x45e, 0xb13, true, false, 63));
  static_assert(!xboxble::supportsPulse(0x45e, 0xb12, true, false, 64));
  for (int failure : {0, 1, 2}) {
    int count = 0, waits = 0;
    bool ok = xboxble::testPulse(
        [&](const xboxble::Report &r) {
          assert(r == (count ? xboxble::stop : xboxble::pulse));
          return ++count != failure;
        },
        [&] { ++waits; });
    assert(count == 2 && waits == int(failure != 1) && ok == (failure == 0));
  }
}
