#include "domain/protocol/xbox_ble.hpp"
#include "native.hpp"
#include <chrono>
#include <stdexcept>
#include <thread>

void testBluetoothPulse(const Native::Pad &pad) {
  auto capability = json_object_object_get(pad.info.get(), "pulseAvailable");
  if (!capability || !json_object_get_int(capability) || pad.published || !pad.bluetooth)
    throw std::runtime_error("Unsupported Bluetooth output");
  if (IOHIDDeviceOpen(pad.handle, kIOHIDOptionsTypeNone) != kIOReturnSuccess)
    throw std::runtime_error("Unable to open Bluetooth controller");
  auto send = [&](const xboxble::Report &report) {
    return IOHIDDeviceSetReport(pad.handle, kIOHIDReportTypeOutput, xboxble::reportId, report.data(),
                                report.size()) == kIOReturnSuccess;
  };
  bool ok = xboxble::testPulse(send, [] { std::this_thread::sleep_for(std::chrono::milliseconds(150)); });
  IOHIDDeviceClose(pad.handle, kIOHIDOptionsTypeNone);
  if (!ok)
    throw std::runtime_error("Bluetooth pulse or stop rejected");
}
