#include "domain/bluetooth.hpp"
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
  using namespace wireless;
  assert(transport("Bluetooth") == Link::ClassicOrUnspecified);
  assert(transport("Bluetooth Low Energy") == Link::LowEnergy);
  assert(transport("BluetoothLowEnergy") == Link::LowEnergy);
  assert(transport("USB") == Link::Other);
  assert(transport("Virtual") == Link::Other);
  assert(controllerClass(0x0508) && controllerClass(0x0504));
  assert(!controllerClass(0x0540) && !controllerClass(0x0580));
  assert(controllerAppearance(0x03c4) && !controllerAppearance(0x03c1));
  assert(advertisedController(true, "Xbox Wireless Controller"));
  assert(!advertisedController(false, "Xbox Wireless Controller"));
  for (auto name : {"Xbox Wireless Headset", "8BitDo Keyboard", "GameSir Mouse", "Wireless Controller",
                    "Xbox Wireless Controller Audio", ""})
    assert(!advertisedController(true, name));
  assert(!battery(-1) && !battery(255) && battery(0) == 0 && battery(100) == 100);
}
