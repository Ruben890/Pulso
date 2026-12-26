#include "domain/bluetooth.hpp"
#include <cassert>

void bluetoothTests() {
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
