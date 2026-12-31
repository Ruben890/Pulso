#include "../../../shared/const/hid_properties.hpp"
#include "bridge.hpp"
#include "const/errors.hpp"
#include <IOKit/hidsystem/IOHIDUserDevice.h>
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
    } catch (...) {
      // The virtual device may already have been removed by macOS.
    }
    device.reset();
  }
}

void Publisher::start(const ControllerIdentity &i, ControllerCapabilities c, bool vibration) {
  if (device)
    throw std::logic_error(pulso::hidErrors::alreadyPublishing);
  auto b = descriptor(c, vibration);
  auto output = vibration ? std::make_shared<hid::OutputRouter>() : nullptr;
  if (!open)
    throw std::logic_error(pulso::hidErrors::missingFactory);
  auto created = open(i, b, output);
  if (!created)
    throw std::runtime_error(pulso::hidErrors::hidCreationReturnedNoDevice);
  buttonCount = c.buttons;
  device = std::move(created);
  router = std::move(output);
}

namespace {
class UserDevice final : public HidSink {
  IOHIDUserDeviceRef device{};

public:
  UserDevice(const ControllerIdentity &i, const Bytes &b, std::shared_ptr<hid::OutputRouter> output) {
    auto dict = CFDictionaryCreateMutable(nullptr, 0, &kCFTypeDictionaryKeyCallBacks,
                                          &kCFTypeDictionaryValueCallBacks);
    if (!dict)
      throw std::bad_alloc();
    std::unique_ptr<const void, decltype(&CFRelease)> properties(dict, CFRelease);
    auto add = [&](CFStringRef k, CFTypeRef v) {
      if (!v)
        throw std::runtime_error(pulso::hidErrors::hidProperty);
      CFDictionarySetValue(dict, k, v);
      CFRelease(v);
    };
    auto str = [&](CFStringRef k, const std::string &v) {
      add(k, CFStringCreateWithCString(nullptr, v.c_str(), kCFStringEncodingUTF8));
    };
    add(hidProperty::descriptor, CFDataCreate(nullptr, b.data(), b.size()));
    str(hidProperty::product, hidProperty::productPrefix + i.product);
    str(hidProperty::manufacturer, i.manufacturer);
    str(hidProperty::serial, hidProperty::serialPrefix + (i.serial.empty() ? i.id : i.serial) + "-" + i.id);
    str(hidProperty::transport, hidProperty::virtualTransport);
    for (auto [key, value] :
         {std::pair{hidProperty::vendorID, i.vid}, std::pair{hidProperty::hidProductID, i.pid}})
      add(key, CFNumberCreate(nullptr, kCFNumberIntType, &value));
    device = IOHIDUserDeviceCreateWithProperties(nullptr, dict, 0);

    if (!device)
      throw std::runtime_error(pulso::hidErrors::deviceCreation);
    if (output) {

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

  UserDevice(const UserDevice &) = delete;
  UserDevice &operator=(const UserDevice &) = delete;

  ~UserDevice() override {
    IOHIDUserDeviceCancel(device);
    CFRelease(device);
  }

  void write(HidInput b) override {
    auto r = IOHIDUserDeviceHandleReportWithTimeStamp(device, mach_absolute_time(), b.data(), b.size());
    if (r)
      throw std::runtime_error(pulso::hidErrors::hidReportFailed + std::to_string(r));
  }
};

std::unique_ptr<HidSink> create(const ControllerIdentity &i, const Bytes &bytes,
                                std::shared_ptr<hid::OutputRouter> router) {
  return std::make_unique<UserDevice>(i, bytes, std::move(router));
}
} // namespace

Publisher::Publisher() : open(create) {}

void Publisher::send(ControllerState s) {
  if (!device)
    throw std::logic_error(pulso::hidErrors::inactivePublisher);
  try {
    device->write(encode(s, buttonCount));
  } catch (...) {
    if (router)
      router->close();
    router.reset();
    device.reset();
    throw;
  }
}
