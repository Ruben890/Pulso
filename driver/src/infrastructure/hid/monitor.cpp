#include "domain/protocol/hid_descriptor.hpp"
#include "native.hpp"
#include <iostream>
#include <stdexcept>

namespace {
struct Reader {
  bool received{};
  bool once;
  std::optional<hid::Layout> layout;
};

void input(void *ctx, IOReturn result, void *, IOHIDReportType, uint32_t id, uint8_t *bytes, CFIndex size) {
  if (result || size <= 0)
    return;
  auto &r = *static_cast<Reader *>(ctx);
  r.received = true;
  std::cout << "report=" << id << " " << hexBytes(bytes, size) << std::endl;
  if (r.layout && id < 256 && r.layout->bits[id]) {
    auto length = (r.layout->bits[id] + 7) / 8;
    std::span<const uint8_t> data(bytes, size_t(size));
    Bytes prefixed;
    if (id && data.size() == length) {
      prefixed.reserve(length + 1);
      prefixed.push_back(uint8_t(id));
      prefixed.insert(prefixed.end(), data.begin(), data.end());
      data = prefixed;
    }
    if (data.size() == length + (id ? 1 : 0)) {
      for (auto &field : r.layout->fields) {
        if (field.id != id)
          continue;
        if (auto value = field.read(data))
          std::cout << "usage=" << field.usage << " value=" << *value << "\n";
      }
      for (const auto &array : r.layout->arrays)
        if (array.first.id == id)
          array.visit(data, [](uint32_t usage) { std::cout << "usage=" << usage << " selected\n"; });
      std::cout.flush();
    }
  }
  if (r.once)
    CFRunLoopStop(CFRunLoopGetCurrent());
}

void removed(void *, IOReturn, void *) { CFRunLoopStop(CFRunLoopGetCurrent()); }
} // namespace

void observe(IOHIDDeviceRef d, bool once) {
  Reader reader{false, once, {}};
  auto descriptor = IOHIDDeviceGetProperty(d, CFSTR("ReportDescriptor"));
  if (descriptor && CFGetTypeID(descriptor) == CFDataGetTypeID()) {
    auto data = static_cast<CFDataRef>(descriptor);
    reader.layout = hid::parse({CFDataGetBytePtr(data), size_t(CFDataGetLength(data))});
  }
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
