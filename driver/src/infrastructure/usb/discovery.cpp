#include "discovery.hpp"
#include "domain/protocol/adapter.hpp"
#include "domain/protocol/receiver.hpp"
#include "domain/protocol/usb_haptics.hpp"
#include "features/calibration/calibration.hpp"
#include <stdexcept>

void check(int r) {
  if (r == LIBUSB_ERROR_ACCESS)
    throw std::runtime_error("Permission Required (USB)");
  if (r == LIBUSB_ERROR_BUSY)
    throw std::runtime_error("Busy (USB)");
  if (r < 0)
    throw std::runtime_error(libusb_error_name(r));
}

namespace {
void interfaces(Device &dev, int count) {
  auto ports = array();
  put(dev.info, "interfaces", ports);
  int matches = 0;
  for (int n = 0; n < count; n++) {
    libusb_config_descriptor *c = nullptr;
    int r = libusb_get_config_descriptor(dev.usb, n, &c);
    if (r) {
      put(dev.info, "configError", libusb_error_name(r));
      continue;
    }
    std::unique_ptr<libusb_config_descriptor, decltype(&libusb_free_config_descriptor)> descriptor(
        c, libusb_free_config_descriptor);
    for (int x = 0; x < c->bNumInterfaces; x++) {
      auto &iface = c->interface[x];
      for (int a = 0; a < iface.num_altsetting; a++) {
        auto &v = iface.altsetting[a];
        Interface i{c->bConfigurationValue, v.bInterfaceNumber,   v.bAlternateSetting,
                    v.bInterfaceClass,      v.bInterfaceSubClass, v.bInterfaceProtocol};
        auto j = object(), eps = array();
        append(ports, j);
        put(j, "configuration", i.config);
        put(j, "interface", i.number);
        put(j, "alt", i.alt);
        put(j, "class", i.cls);
        put(j, "subclass", i.sub);
        put(j, "protocol", i.proto);
        put(j, "extra", hexBytes(v.extra, v.extra_length));
        put(j, "endpoints", eps);
        bool ambiguous = false;
        for (int k = 0; k < v.bNumEndpoints; k++) {
          auto &e = v.endpoint[k];
          auto ep = object();
          append(eps, ep);
          put(ep, "address", e.bEndpointAddress);
          put(ep, "transfer", e.bmAttributes & 3);
          put(ep, "maxPacket", e.wMaxPacketSize);
          put(ep, "interval", e.bInterval);
          if ((e.bmAttributes & 3) != LIBUSB_TRANSFER_TYPE_INTERRUPT)
            continue;
          if (e.bEndpointAddress & 128) {
            ambiguous |= i.in != 0;
            i.in = e.bEndpointAddress;
            i.size = e.wMaxPacketSize & 2047;
          } else {
            ambiguous |= i.out != 0;
            i.out = e.bEndpointAddress;
          }
        }
        if (!ambiguous && count == 1) {
          if (auto slot = xboxreceiver::slot(dev.d.identity, i)) {
            dev.receiverPorts[*slot] = i;
            put(j, "receiverSlot", int(*slot + 1));
          }
        }
        if (!i.alt && !ambiguous)
          if (auto adapter = probe(i)) {
            matches++;
            dev.d.port = i;
            dev.d.protocol = adapter->kind();
          }
      }
    }
  }
  if (matches > 1) {
    dev.d.protocol = Protocol::Unknown;
    put(dev.info, "ambiguous", 1);
  }
}
} // namespace

Inventory::Inventory(const Profiles &profiles) {
  libusb_device **list{};
  auto count = libusb_get_device_list(nullptr, &list);
  if (count < 0)
    check(static_cast<int>(count));
  retained.reset(list);
  for (ssize_t n = 0; n < count; n++) {
    auto usb = list[n];
    libusb_device_descriptor b{};
    if (libusb_get_device_descriptor(usb, &b))
      continue;
    Device dev{usb, {}};
    auto &d = dev.d;
    auto &i = d.identity;
    auto j = dev.info;
    i.vid = b.idVendor;
    i.pid = b.idProduct;
    auto session = libusb_get_session_data(usb);
    int loc = identify(i, session);
    i.id = loc ? std::to_string(uint32_t(loc)) : std::to_string(session);
    put(j, "id", i.id);
    put(j, "connection", std::to_string(session));
    put(j, "vid", i.vid);
    put(j, "pid", i.pid);
    put(j, "product", i.product);
    put(j, "manufacturer", i.manufacturer);
    put(j, "usbVersion", b.bcdUSB);
    put(j, "version", b.bcdDevice);
    put(j, "class", b.bDeviceClass);
    put(j, "subclass", b.bDeviceSubClass);
    put(j, "deviceProtocol", b.bDeviceProtocol);
    put(j, "speed", libusb_get_device_speed(usb));
    put(j, "configurations", b.bNumConfigurations);
    interfaces(dev, b.bNumConfigurations);
    for (auto &p : native.pads) {
      if (p.bluetooth || p.vid != i.vid || p.pid != i.pid)
        continue;
      if (p.published) {
        if (d.state == ControllerConnectionState::Native)
          continue;
        auto serial = IOHIDDeviceGetProperty(p.handle, CFSTR("SerialNumber"));
        char value[1024]{};
        if (serial && CFGetTypeID(serial) == CFStringGetTypeID() &&
            CFStringGetCString((CFStringRef)serial, value, sizeof value, kCFStringEncodingUTF8) &&
            std::string(value).ends_with("-" + i.id))
          d.state = ControllerConnectionState::Managed;
        continue;
      }
      if (loc && p.location && p.location != loc)
        continue;
      d.state = ControllerConnectionState::Native;
      d.protocol = p.kind;
      put(j, "hid", p.info);
      if (loc && p.location == loc) {
        if (dev.native) {
          dev.native = nullptr;
          json_object_object_del(j.get(), "hapticRegistry");
          put(j, "ambiguous", 1);
          break;
        }
        dev.native = p.handle;
        auto id = json_object_object_get(p.info.get(), "registryID");
        if (id)
          put(j, "hapticRegistry", std::string(json_object_get_string(id)));
      }
    }
    if (profiles.allows(d))
      d.profile = profiles.routes.at({i.vid, i.pid});
    d.approved = profiles.allows(d) && d.state == ControllerConnectionState::Unknown &&
                 d.profile != VirtualProfile::NativePassthrough;
    put(j, "published", d.state == ControllerConnectionState::Managed);
    put(j, "nativeHID", d.state == ControllerConnectionState::Native);
    if (d.approved || (d.state == ControllerConnectionState::Managed && profiles.allows(d))) {
      d.config = profiles.settings.at({i.vid, i.pid});
      d.config.calibration.leftYToRightXPermille = localCompensation(i);
      if (d.protocol == Protocol::Gip)
        loadPreferences(i, d.config);
      put(j, "leftYToRightXPermille", d.config.calibration.leftYToRightXPermille);
    }
    put(j, "protocol", names[int(d.protocol)]);
    put(j, "approved", d.approved);
    const auto motors = haptics::usbCapabilities(d);
    if (motors.rumble && session)
      put(j, "usbMotors", motors.triggers ? 3 : 1);
    std::string status = "Unknown";
    if (d.state == ControllerConnectionState::Native)
      status = "Native HID detected";
    else if (d.state == ControllerConnectionState::Managed)
      status = "Managed";
    else if (d.approved)
      status = "Profile matched";
    else if (d.protocol != Protocol::Unknown)
      status = "Unverified";
    put(j, "status", status);
    devices.push_back(dev);
  }
}

Device &Inventory::find(const std::string &id) {
  for (auto &v : devices)
    if (v.d.identity.id == id)
      return v;
  throw std::runtime_error("Device not found");
}
