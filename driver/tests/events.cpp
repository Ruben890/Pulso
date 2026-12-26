#include "infrastructure/usb/events.hpp"
#include "infrastructure/usb/capacity.hpp"
#include "infrastructure/usb/share_watchdog.hpp"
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

namespace {
void capacityTests() {
  TransferCapacity first(1), second(2);
  {
    TransferCapacity a(1), b(1), c(1);
    try {
      TransferCapacity excess(1);
      assert(false);
    } catch (const std::runtime_error &) {
    }
    c.retire();
    assert(!first.available() && second.available());
  }
  assert(first.available());
}
} // namespace

void usbEventTests() {
  capacityTests();
  unsigned missed = 0;
  for (int n = 0; n < 31; ++n)
    assert(!usb::ShareWatchdog::expired(3, 3, missed));
  assert(!usb::ShareWatchdog::expired(3, 4, missed) && missed == 0);
  for (int n = 0; n < 31; ++n)
    assert(!usb::ShareWatchdog::expired(4, 4, missed));
  assert(usb::ShareWatchdog::expired(4, 4, missed));
  {
    UsbEvents failed([](libusb_context *, timeval *) -> int { return LIBUSB_ERROR_IO; });
    for (int n = 0; n < 100 && failed.failuresObserved() < 3; ++n)
      std::this_thread::sleep_for(std::chrono::milliseconds(5));
    assert(failed.failuresObserved() >= 3 && failed.error() == LIBUSB_ERROR_IO);
  }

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
