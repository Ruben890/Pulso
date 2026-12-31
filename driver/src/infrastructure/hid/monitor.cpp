#include "../../../shared/const/hid_properties.hpp"
#include "const/errors.hpp"
#include "const/output.hpp"
#include "domain/protocol/hid_descriptor.hpp"
#include "domain/protocol/sony.hpp"
#include "native.hpp"
#include <iostream>
#include <stdexcept>

namespace {
struct Reader {
  bool received{};
  bool once;
  sony::Family model;
  sony::Link link;
  bool failed{};
  std::optional<hid::Layout> layout;
};

void input(void *ctx, IOReturn result, void *, IOHIDReportType, uint32_t id, uint8_t *bytes,
           CFIndex size) noexcept try {
  if (result || !ctx || !bytes || size <= 0 || size > 65536 || id > 255)
    return;
  auto &r = *static_cast<Reader *>(ctx);
  r.received = true;
  std::cout << monitorText::report << id << " " << hexBytes(bytes, size) << std::endl;
  if (r.model != sony::Family::Other) {
    std::span<const uint8_t> raw(bytes, size_t(size));
    std::array<uint8_t, 78> prefixed{};
    if (id && (size == 63 || size == 77 || size == 9)) {
      prefixed[0] = uint8_t(id);
      std::copy(raw.begin(), raw.end(), prefixed.begin() + 1);
      raw = {prefixed.data(), size_t(size + 1)};
    }
    if (auto reading = sony::decode(r.model, r.link, raw); reading && reading->extended) {
      for (size_t i = 0; i < 3; ++i)
        std::cout << monitorText::axis << i << monitorText::gyro << reading->gyro[i]
                  << monitorText::acceleration << reading->acceleration[i] << '\n';
      for (auto touch : reading->contacts)
        if (touch.active)
          std::cout << monitorText::touch << unsigned(touch.id) << monitorText::x << touch.x << monitorText::y
                    << touch.y << '\n';
      if (reading->battery)
        std::cout << monitorText::battery << *reading->battery << '\n';
    }
  }
  if (r.layout && r.layout->bits[id]) {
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
          std::cout << monitorText::usage << field.usage << monitorText::value << *value << '\n';
      }
      for (const auto &array : r.layout->arrays)
        if (array.first.id == id)
          array.visit(data, [](uint32_t usage) {
            std::cout << monitorText::usage << usage << monitorText::selected;
          });
      std::cout.flush();
    }
  }
  if (r.once)
    CFRunLoopStop(CFRunLoopGetCurrent());
} catch (...) {

  if (ctx)
    static_cast<Reader *>(ctx)->failed = true;
  CFRunLoopStop(CFRunLoopGetCurrent());
}

void removed(void *, IOReturn, void *) { CFRunLoopStop(CFRunLoopGetCurrent()); }
} // namespace

void observe(IOHIDDeviceRef d, bool once, int vid, int pid, bool bluetooth) {
  Reader reader{false, once, sony::family(vid, pid), bluetooth ? sony::Link::Bluetooth : sony::Link::USB,
                false, {}};
  auto descriptor = IOHIDDeviceGetProperty(d, hidProperty::descriptor);
  if (descriptor && CFGetTypeID(descriptor) == CFDataGetTypeID()) {
    auto data = static_cast<CFDataRef>(descriptor);
    reader.layout = hid::parse({CFDataGetBytePtr(data), size_t(CFDataGetLength(data))});
  }
  Bytes buffer(65536);
  if (IOHIDDeviceOpen(d, 0))
    throw std::runtime_error(pulso::hidErrors::hidOpenFailedCheckAccessOrBusy);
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
  if (reader.failed)
    throw std::runtime_error(pulso::hidErrors::hidMonitorError);
  if (!reader.received)
    throw std::runtime_error(pulso::hidErrors::noNativeHidInputObserved);
}
