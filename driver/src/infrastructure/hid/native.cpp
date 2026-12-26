#include "native.hpp"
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
  if (IOServiceGetMatchingServices(kIOMainPortDefault, IOServiceMatching("IOUSBHostDevice"), &list))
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
    if (uint64_t(get(CFSTR("sessionID"), number)) == session && get(CFSTR("idVendor"), number) == i.vid &&
        get(CFSTR("idProduct"), number) == i.pid) {
      i.product = get(CFSTR("USB Product Name"), stringValue);
      i.manufacturer = get(CFSTR("USB Vendor Name"), stringValue);
      i.serial = get(CFSTR("USB Serial Number"), stringValue);
      location = get(CFSTR("locationID"), number);
    }
    IOObjectRelease(service);
  }
  IOObjectRelease(list);
  return location;
}

Native::Native() {
  auto manager = static_cast<IOHIDManagerRef>(const_cast<void *>(managerOwner.get()));
  if (!manager)
    throw std::runtime_error("IOHIDManager unavailable");
  IOHIDManagerSetDeviceMatching(manager, nullptr);
  auto set = IOHIDManagerCopyDevices(manager);
  snapshot.reset(set);
  if (!set)
    return;
  std::vector<const void *> devices(CFSetGetCount(set));
  CFSetGetValues(set, devices.data());
  for (auto raw : devices) {
    auto d = (IOHIDDeviceRef)raw;
    Protocol p{};
    if (IOHIDDeviceConformsTo(d, 1, 5))
      p = Protocol::Gamepad;
    else if (IOHIDDeviceConformsTo(d, 1, 4))
      p = Protocol::Joystick;
    else
      continue;
    auto prop = [&](CFStringRef k) { return IOHIDDeviceGetProperty(d, k); };
    auto num = [&](CFStringRef k) { return int(number(prop(k))); };
    auto name = stringValue(prop(CFSTR("Product")));
    auto transport = stringValue(prop(CFSTR("Transport")));
    auto serial = stringValue(prop(CFSTR("SerialNumber")));
    Pad pad{num(CFSTR("VendorID")),
            num(CFSTR("ProductID")),
            num(CFSTR("LocationID")),
            p,
            name.starts_with("UDC ") && stringValue(prop(CFSTR("SerialNumber"))).starts_with("UDC-"),
            object(),
            d,
            wireless::transport(transport) != wireless::Link::Other,
            serial};
    auto j = pad.info;
    uint64_t registry{};
    auto service = IOHIDDeviceGetService(d);
    if (service && IORegistryEntryGetRegistryEntryID(service, &registry) == KERN_SUCCESS)
      put(j, "registryID", std::to_string(registry));
    put(j, "transport", transport);
    auto battery = prop(CFSTR("BatteryPercent"));
    if (battery && CFGetTypeID(battery) == CFNumberGetTypeID()) {
      auto level = number(battery);
      if (level >= 0 && level <= 100)
        put(j, "batteryPercent", int(level));
    }
    put(j, "product", name);
    put(j, "vid", pad.vid);
    put(j, "pid", pad.pid);
    put(j, "location", pad.location);
    put(j, "type", names[int(p)]);
    auto data = prop(CFSTR("ReportDescriptor"));
    if (data && CFGetTypeID(data) == CFDataGetTypeID()) {
      auto b = (CFDataRef)data;
      if (CFDataGetLength(b) <= 65535)
        put(j, "descriptor", hexBytes(CFDataGetBytePtr(b), int(CFDataGetLength(b))));
      if (auto layout = hid::parse({CFDataGetBytePtr(b), size_t(CFDataGetLength(b))})) {
        if (xboxble::supportsPulse(pad.vid, pad.pid, pad.bluetooth, pad.published,
                                   layout->outputBits[xboxble::reportId]))
          put(j, "pulseAvailable", 1);
        if (!pad.bluetooth && !pad.published && sony::family(pad.vid, pad.pid) != sony::Family::Other &&
            layout->bits[1] == (sony::family(pad.vid, pad.pid) == sony::Family::DualShock3 ? 384u : 504u))
          put(j, "extendedLab", 1);
        auto c = layout->capabilities;
        put(j, "descriptorButtons", c.buttons);
        put(j, "descriptorAxes", c.axes);
        put(j, "descriptorHat", c.hat);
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
      put(j, "buttons", buttons);
      put(j, "axes", axes);
      put(j, "hat", hat);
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
    auto id = json_object_object_get(pad.info.get(), "registryID");
    if (!id)
      continue;
    std::string registry = json_object_get_string(id);
    auto row = object();
    put(row, "id", "bt-" + registry);
    put(row, "connection", registry);
    put(row, "medium", "bluetooth");
    put(row, "vid", pad.vid);
    put(row, "pid", pad.pid);
    put(row, "product", json_object_get_string(json_object_object_get(pad.info.get(), "product")));
    put(row, "manufacturer", stringValue(IOHIDDeviceGetProperty(pad.handle, CFSTR("Manufacturer"))));
    put(row, "serial", pad.serial);
    put(row, "protocol", names[int(pad.kind)]);
    put(row, "nativeHID", 1);
    put(row, "published", 0);
    put(row, "approved", 0);
    put(row, "hid", pad.info);
    append(list, row);
  }
}
