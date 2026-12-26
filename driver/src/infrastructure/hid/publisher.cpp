#include "bridge.hpp"
#include <mach/mach_time.h>
#include <memory>
#include <stdexcept>

Publisher::~Publisher() { stop(); }

void Publisher::stop() noexcept {
  if (router) {
    router->close();
    router.reset();
  }
  if (device) {
    try {
      send({});
    } catch (const std::exception &) {
      // The virtual device may already have been removed by macOS.
    }
    IOHIDUserDeviceCancel(device);
    CFRelease(device);
    device = nullptr;
  }
}

void Publisher::start(const ControllerIdentity &i, ControllerCapabilities c, bool vibration) {
  if (device)
    throw std::logic_error("Already publishing");
  auto b = descriptor(c, vibration);
  auto output = vibration ? std::make_shared<hid::OutputRouter>() : nullptr;
  auto dict =
      CFDictionaryCreateMutable(nullptr, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
  if (!dict)
    throw std::bad_alloc();
  std::unique_ptr<const void, decltype(&CFRelease)> properties(dict, CFRelease);
  auto add = [&](CFStringRef k, CFTypeRef v) {
    if (!v)
      throw std::runtime_error("HID property");
    CFDictionarySetValue(dict, k, v);
    CFRelease(v);
  };
  auto str = [&](CFStringRef k, const std::string &v) {
    add(k, CFStringCreateWithCString(nullptr, v.c_str(), kCFStringEncodingUTF8));
  };
  add(CFSTR("ReportDescriptor"), CFDataCreate(nullptr, b.data(), b.size()));
  str(CFSTR("Product"), "UDC " + i.product);
  str(CFSTR("Manufacturer"), i.manufacturer);
  str(CFSTR("SerialNumber"), "UDC-" + (i.serial.empty() ? i.id : i.serial) + "-" + i.id);
  str(CFSTR("Transport"), "Virtual");
  for (auto [key, value] : {std::pair{CFSTR("VendorID"), i.vid}, std::pair{CFSTR("ProductID"), i.pid}})
    add(key, CFNumberCreate(nullptr, kCFNumberIntType, &value));
  device = IOHIDUserDeviceCreateWithProperties(nullptr, dict, 0);

  if (!device)
    throw std::runtime_error(
        "IOHIDUserDevice creation failed. Check com.apple.developer.hid.virtual.device entitlement");
  if (output) {
    router = output;
    IOHIDUserDeviceRegisterSetReportBlock(
        device, ^IOReturn(IOHIDReportType type, uint32_t id, const uint8_t *bytes, CFIndex length) {
          if (type != kIOHIDReportTypeOutput || !bytes || length != 4)
            return kIOReturnBadArgument;
          try {
            return output->submit(id, {bytes, 4}) ? kIOReturnSuccess : kIOReturnNotPermitted;
          } catch (...) {
            return kIOReturnError;
          }
        });
  }
  IOHIDUserDeviceSetDispatchQueue(device, dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0));
  IOHIDUserDeviceActivate(device);
}

void Publisher::send(ControllerState s) {
  if (!device)
    throw std::logic_error("Inactive HID publisher");
  auto b = encode(s);
  auto r = IOHIDUserDeviceHandleReportWithTimeStamp(device, mach_absolute_time(), b.data(), b.size());
  if (r)
    throw std::runtime_error("HID report failed " + std::to_string(r));
}
