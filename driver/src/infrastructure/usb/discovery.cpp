#include "discovery.hpp"
#include "../../../shared/const/hid_properties.hpp"
#include "../../../shared/const/json/device.hpp"
#include "../../../shared/const/json/profile.hpp"
#include "../../../shared/const/protocol_names.hpp"
#include "const/errors.hpp"
#include "const/output.hpp"
#include "domain/protocol/adapter.hpp"
#include "domain/protocol/receiver.hpp"
#include "domain/protocol/usb_haptics.hpp"
#include "features/calibration/calibration.hpp"
#include <stdexcept>

void check(int r) {
  if (r == LIBUSB_ERROR_ACCESS)
    throw std::runtime_error(pulso::usbErrors::permissionRequiredUsb);
  if (r == LIBUSB_ERROR_BUSY)
    throw std::runtime_error(pulso::usbErrors::busyUsb);
  if (r < 0)
    throw std::runtime_error(libusb_error_name(r));
}

namespace {
void interfaces(Device &dev, int count) {
  auto ports = array();
  put(dev.info, jsonFields::device::interfaces, ports);
  int matches = 0;
  for (int n = 0; n < count; n++) {
    libusb_config_descriptor *c = nullptr;
    int r = libusb_get_config_descriptor(dev.usb, n, &c);
    if (r) {
      put(dev.info, jsonFields::device::configError, libusb_error_name(r));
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
        put(j, jsonFields::device::configuration, i.config);
        put(j, jsonFields::device::interface, i.number);
        put(j, jsonFields::device::alt, i.alt);
        put(j, jsonFields::device::deviceClass, i.cls);
        put(j, jsonFields::device::subclass, i.sub);
        put(j, jsonFields::device::protocol, i.proto);
        put(j, jsonFields::device::extra, hexBytes(v.extra, v.extra_length));
        put(j, jsonFields::device::endpoints, eps);
        bool ambiguous = false;
        for (int k = 0; k < v.bNumEndpoints; k++) {
          auto &e = v.endpoint[k];
          auto ep = object();
          append(eps, ep);
          put(ep, jsonFields::device::address, e.bEndpointAddress);
          put(ep, jsonFields::device::transfer, e.bmAttributes & 3);
          put(ep, jsonFields::device::maxPacket, e.wMaxPacketSize);
          put(ep, jsonFields::device::interval, e.bInterval);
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
            put(j, jsonFields::device::receiverSlot, int(*slot + 1));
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
    put(dev.info, jsonFields::device::ambiguous, 1);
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
    put(j, jsonFields::device::id, i.id);
    put(j, jsonFields::device::connection, std::to_string(session));
    put(j, jsonFields::device::vid, i.vid);
    put(j, jsonFields::device::pid, i.pid);
    put(j, jsonFields::device::product, i.product);
    put(j, jsonFields::device::manufacturer, i.manufacturer);
    put(j, jsonFields::device::usbVersion, b.bcdUSB);
    put(j, jsonFields::device::version, b.bcdDevice);
    put(j, jsonFields::device::deviceClass, b.bDeviceClass);
    put(j, jsonFields::device::subclass, b.bDeviceSubClass);
    put(j, jsonFields::device::deviceProtocol, b.bDeviceProtocol);
    put(j, jsonFields::device::speed, libusb_get_device_speed(usb));
    put(j, jsonFields::device::configurations, b.bNumConfigurations);
    interfaces(dev, b.bNumConfigurations);
    for (auto &p : native.pads) {
      if (p.bluetooth || p.vid != i.vid || p.pid != i.pid)
        continue;
      if (p.published) {
        if (d.state == ControllerConnectionState::Native)
          continue;
        auto serial = IOHIDDeviceGetProperty(p.handle, hidProperty::serial);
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
      put(j, jsonFields::device::hid, p.info);
      if (loc && p.location == loc) {
        if (dev.native) {
          dev.native = nullptr;
          json_object_object_del(j.get(), jsonFields::device::hapticRegistry);
          put(j, jsonFields::device::ambiguous, 1);
          break;
        }
        dev.native = p.handle;
        auto id = json_object_object_get(p.info.get(), jsonFields::device::registryID);
        if (id)
          put(j, jsonFields::device::hapticRegistry, std::string(json_object_get_string(id)));
      }
    }
    if (profiles.allows(d))
      d.profile = profiles.routes.at({i.vid, i.pid});
    d.approved = profiles.allows(d) && d.state == ControllerConnectionState::Unknown &&
                 d.profile != VirtualProfile::NativePassthrough;
    put(j, jsonFields::device::published, d.state == ControllerConnectionState::Managed);
    put(j, jsonFields::device::nativeHID, d.state == ControllerConnectionState::Native);
    if (d.approved || (d.state == ControllerConnectionState::Managed && profiles.allows(d))) {
      d.config = profiles.settings.at({i.vid, i.pid});
      d.config.calibration.leftYToRightXPermille = localCompensation(i);
      if (d.protocol == Protocol::Gip)
        loadPreferences(i, d.config);
      put(j, jsonFields::profile::leftYToRightXPermille, d.config.calibration.leftYToRightXPermille);
    }
    put(j, jsonFields::device::protocol, protocolNames::encode(d.protocol));
    put(j, jsonFields::device::approved, d.approved);
    const auto motors = haptics::usbCapabilities(d);
    if (motors.rumble && session)
      put(j, jsonFields::device::usbMotors, motors.triggers ? 3 : 1);
    std::string status = sessionText::unknown;
    if (d.state == ControllerConnectionState::Native)
      status = sessionText::nativeDetected;
    else if (d.state == ControllerConnectionState::Managed)
      status = sessionText::managed;
    else if (d.approved)
      status = sessionText::matched;
    else if (d.protocol != Protocol::Unknown)
      status = sessionText::unverified;
    put(j, jsonFields::device::status, status);
    devices.push_back(dev);
  }
}

Device &Inventory::find(const std::string &id) {
  for (auto &v : devices)
    if (v.d.identity.id == id)
      return v;
  throw std::runtime_error(pulso::usbErrors::deviceNotFound);
}
