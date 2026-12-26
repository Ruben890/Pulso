#include "native.hpp"
#include <iostream>
#include <stdexcept>

namespace {
struct Reader {
  bool received{};
  bool once;
};

void input(void *ctx, IOReturn result, void *, IOHIDReportType, uint32_t id, uint8_t *bytes, CFIndex size) {
  if (result || size <= 0)
    return;
  auto &r = *static_cast<Reader *>(ctx);
  r.received = true;
  std::cout << "report=" << id << " " << hexBytes(bytes, size) << std::endl;
  if (r.once)
    CFRunLoopStop(CFRunLoopGetCurrent());
}

void removed(void *, IOReturn, void *) { CFRunLoopStop(CFRunLoopGetCurrent()); }
} // namespace

void observe(IOHIDDeviceRef d, bool once) {
  Reader reader{false, once};
  Bytes buffer(65536);
  if (IOHIDDeviceOpen(d, 0))
    throw std::runtime_error("HID open failed: check access or busy device");
  auto loop = CFRunLoopGetCurrent();
  IOHIDDeviceRegisterInputReportCallback(d, buffer.data(), buffer.size(), input, &reader);
  IOHIDDeviceRegisterRemovalCallback(d, removed, nullptr);
  IOHIDDeviceScheduleWithRunLoop(d, loop, kCFRunLoopDefaultMode);
  if (once)
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 5, false);
  else
    CFRunLoopRun();
  IOHIDDeviceUnscheduleFromRunLoop(d, loop, kCFRunLoopDefaultMode);
  IOHIDDeviceClose(d, 0);
  if (!reader.received)
    throw std::runtime_error("No native HID input observed");
}
