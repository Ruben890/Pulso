#include "infrastructure/usb/events.hpp"
#include <cassert>

namespace {
std::atomic<int> calls{};

int pump(libusb_context *, timeval *) {
  int count = ++calls;
  if (count == 1)
    return LIBUSB_ERROR_INTERRUPTED;
  if (count == 2)
    return LIBUSB_ERROR_IO;
  std::this_thread::sleep_for(std::chrono::milliseconds(1));
  return 0;
}
} // namespace

void usbEventTests() {
  {
    UsbEvents loop(pump);
    auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(2);
    while ((calls < 4 || loop.error()) && std::chrono::steady_clock::now() < deadline)
      std::this_thread::sleep_for(std::chrono::milliseconds(1));
    assert(calls >= 4 && !loop.error());
  }
  auto stopped = calls.load();
  std::this_thread::sleep_for(std::chrono::milliseconds(5));
  assert(calls == stopped);
}
