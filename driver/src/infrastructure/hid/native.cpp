#include "native.hpp"
#include "../../../shared/const/hid_properties.hpp"
#include "../../../shared/const/identity.hpp"
#include "../../../shared/const/json/device.hpp"
#include "../../../shared/const/protocol_names.hpp"
#include "const/errors.hpp"
#include "const/inventory.hpp"
#include "domain/bluetooth.hpp"
#include "domain/protocol/hid_descriptor.hpp"
#include "domain/protocol/sony.hpp"
#include "domain/protocol/xbox_ble.hpp"
#include <IOKit/IOKitLib.h>
#include <iostream>

namespace {
int64_t number(CFTypeRef v) {
  int64_t n = 0;
  if (v && CFGetTypeID(v) == CFNumberGetTypeID())
    CFNumberGetValue((CFNumberRef)v, kCFNumberSInt64Type, &n);
  return n;
}

std::string stringValue(CFTypeRef v) {
  char b[1024]{};
  if (v && CFGetTypeID(v) == CFStringGetTypeID() &&
      CFStringGetCString((CFStringRef)v, b, sizeof b, kCFStringEncodingUTF8))
    return b;
  return {};
}
} // namespace

int identify(ControllerIdentity &i, uint64_t session) {
  io_iterator_t list;
  if (IOServiceGetMatchingServices(kIOMainPortDefault, IOServiceMatching(hidProperty::usbHostDevice), &list))
    return 0;
  int location = 0;
  while (auto service = IOIteratorNext(list)) {
    auto get = [&](CFStringRef k, auto convert) {
      auto v = IORegistryEntryCreateCFProperty(service, k, nullptr, 0);
      auto result = convert(v);
      if (v)
        CFRelease(v);
      return result;
    };
    if (uint64_t(get(hidProperty::sessionID, number)) == session &&
        get(hidProperty::vendor, number) == i.vid && get(hidProperty::productID, number) == i.pid) {
      i.product = get(hidProperty::usbProduct, stringValue);
      i.manufacturer = get(hidProperty::usbVendor, stringValue);
      i.serial = get(hidProperty::usbSerial, stringValue);
      location = get(hidProperty::location, number);
    }
    IOObjectRelease(service);
  }
  IOObjectRelease(list);
  return location;
}

Native::Native() {
  auto manager = static_cast<IOHIDManagerRef>(const_cast<void *>(managerOwner.get()));
  if (!manager)
    throw std::runtime_error(pulso::hidErrors::iohidmanagerUnavailable);
  IOHIDManagerSetDeviceMatching(manager, nullptr);
  auto set = IOHIDManagerCopyDevices(manager);
  snapshot.reset(set);
  if (!set)
    return;
  std::vector<const void *> devices(CFSetGetCount(set));
  CFSetGetValues(set, devices.data());
  for (auto raw : devices) {
    auto d = (IOHIDDeviceRef)raw;
    Protocol p = Protocol::Unknown;
    if (IOHIDDeviceConformsTo(d, 1, 5))
      p = Protocol::Gamepad;
    else if (IOHIDDeviceConformsTo(d, 1, 4))
      p = Protocol::Joystick;
    else
      continue;
    auto prop = [&](CFStringRef k) { return IOHIDDeviceGetProperty(d, k); };
    auto num = [&](CFStringRef k) { return int(number(prop(k))); };
    auto name = stringValue(prop(hidProperty::product));
    auto transport = stringValue(prop(hidProperty::transport));
    auto serial = stringValue(prop(hidProperty::serial));
    Pad pad{num(hidProperty::vendorID),
            num(hidProperty::hidProductID),
            num(hidProperty::hidLocation),
            p,
            name.starts_with(hidProperty::productPrefix) &&
                stringValue(prop(hidProperty::serial)).starts_with(hidProperty::serialPrefix),
            object(),
            d,
            wireless::transport(transport) != wireless::Link::Other,
            serial};
    auto j = pad.info;
    uint64_t registry{};
    auto service = IOHIDDeviceGetService(d);
    if (service && IORegistryEntryGetRegistryEntryID(service, &registry) == KERN_SUCCESS)
      put(j, jsonFields::device::registryID, std::to_string(registry));
    put(j, jsonFields::device::transport, transport);
    auto battery = prop(hidProperty::battery);
    if (battery && CFGetTypeID(battery) == CFNumberGetTypeID()) {
      auto level = number(battery);
      if (level >= 0 && level <= 100)
        put(j, jsonFields::device::batteryPercent, int(level));
    }
    put(j, jsonFields::device::product, name);
    put(j, jsonFields::device::vid, pad.vid);
    put(j, jsonFields::device::pid, pad.pid);
    put(j, jsonFields::device::location, pad.location);
    put(j, jsonFields::device::type, protocolNames::encode(p));
    auto data = prop(hidProperty::descriptor);
    if (data && CFGetTypeID(data) == CFDataGetTypeID()) {
      auto b = (CFDataRef)data;
      if (CFDataGetLength(b) <= 65535)
        put(j, jsonFields::device::descriptor, hexBytes(CFDataGetBytePtr(b), int(CFDataGetLength(b))));
      if (auto layout = hid::parse({CFDataGetBytePtr(b), size_t(CFDataGetLength(b))})) {
        if (xboxble::supportsPulse(pad.vid, pad.pid, pad.bluetooth, pad.published,
                                   layout->outputBits[xboxble::reportId]))
          put(j, jsonFields::device::pulseAvailable, 1);
        if (!pad.bluetooth && !pad.published && sony::family(pad.vid, pad.pid) != sony::Family::Other &&
            layout->bits[1] == (sony::family(pad.vid, pad.pid) == sony::Family::DualShock3 ? 384u : 504u))
          put(j, jsonFields::device::extendedLab, 1);
        auto c = layout->capabilities;
        put(j, jsonFields::device::descriptorButtons, c.buttons);
        put(j, jsonFields::device::descriptorAxes, c.axes);
        put(j, jsonFields::device::descriptorHat, c.hat);
      }
    }
    auto elements = IOHIDDeviceCopyMatchingElements(d, nullptr, 0);
    Owner elementOwner(elements, CFRelease);
    if (elements) {
      int buttons = 0, axes = 0, hat = 0;
      for (int k = 0; k < CFArrayGetCount(elements); k++) {
        auto e = (IOHIDElementRef)CFArrayGetValueAtIndex(elements, k);
        if (IOHIDElementGetType(e) > kIOHIDElementTypeInput_ScanCodes)
          continue;
        auto page = IOHIDElementGetUsagePage(e), u = IOHIDElementGetUsage(e);
        buttons += page == 9;
        axes += page == 1 && u >= 48 && u <= 56;
        hat += page == 1 && u == 57;
      }
      put(j, jsonFields::device::buttons, buttons);
      put(j, jsonFields::device::axes, axes);
      put(j, jsonFields::device::hat, hat);
    }
    pads.push_back(pad);
  }
}

void Native::status(bool published) {
  auto a = array();
  for (auto &p : pads)
    if (p.published == published)
      append(a, p.info);
  std::cout << dump(a) << std::endl;
}

void Native::appendBluetooth(Json list) const {
  for (const auto &pad : pads) {
    if (!pad.bluetooth || pad.published)
      continue;
    auto id = json_object_object_get(pad.info.get(), jsonFields::device::registryID);
    if (!id)
      continue;
    std::string registry = json_object_get_string(id);
    auto row = object();
    put(row, jsonFields::device::id, identityFormat::bluetooth + registry);
    put(row, jsonFields::device::connection, registry);
    put(row, jsonFields::device::medium, bluetooth::inventory::medium);
    put(row, jsonFields::device::vid, pad.vid);
    put(row, jsonFields::device::pid, pad.pid);
    put(row, jsonFields::device::product,
        json_object_get_string(json_object_object_get(pad.info.get(), jsonFields::device::product)));
    put(row, jsonFields::device::manufacturer,
        stringValue(IOHIDDeviceGetProperty(pad.handle, hidProperty::manufacturer)));
    put(row, jsonFields::device::serial, pad.serial);
    put(row, jsonFields::device::protocol, protocolNames::encode(pad.kind));
    put(row, jsonFields::device::nativeHID, 1);
    put(row, jsonFields::device::published, 0);
    put(row, jsonFields::device::approved, 0);
    put(row, jsonFields::device::hid, pad.info);
    append(list, row);
  }
}
