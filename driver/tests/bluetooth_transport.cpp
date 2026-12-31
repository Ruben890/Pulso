#include "domain/bluetooth.hpp"
#include <cassert>

void bluetoothTransportTests() {
  using namespace wireless;
  assert(transport("Bluetooth") == Link::ClassicOrUnspecified);
  assert(transport("Bluetooth Low Energy") == Link::LowEnergy);
  assert(transport("BluetoothLowEnergy") == Link::LowEnergy);
  static_assert(transport("Bluetooth LE") == Link::LowEnergy);
  assert(transport("USB") == Link::Other);
  assert(transport("Virtual") == Link::Other);
  assert(controllerClass(0x0508) && controllerClass(0x0504));
  assert(!controllerClass(0x0540) && !controllerClass(0x0580));
  assert(controllerAppearance(0x03c4) && !controllerAppearance(0x03c1));
  assert(!battery(-1) && !battery(255) && battery(0) == 0 && battery(100) == 100);
}
