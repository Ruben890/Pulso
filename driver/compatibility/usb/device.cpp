#include "../../shared/const/environment.hpp"
#include "const/usbTrace.hpp"
#include "domain/protocol/adapter.hpp"
#include "features/calibration/calibration.hpp"
#include "features/profiles/catalog_path.hpp"
#include "features/profiles/profiles.hpp"
#include "infrastructure/hid/native.hpp"
#include "udc.h"
#include <cstdio>
#include <dlfcn.h>
#include <libusb-1.0/libusb.h>

namespace {
uint8_t gipEndpoint(libusb_device *dev, unsigned char *ifaceNumber, unsigned char *output) {
  libusb_config_descriptor *raw = nullptr;
  if (libusb_get_active_config_descriptor(dev, &raw) != 0 && libusb_get_config_descriptor(dev, 0, &raw) != 0)
    return 0;
  std::unique_ptr<libusb_config_descriptor, decltype(&libusb_free_config_descriptor)> config(
      raw, libusb_free_config_descriptor);
  uint8_t selected = 0;
  for (int j = 0; j < config->bNumInterfaces; ++j) {
    const auto &iface = config->interface[j];
    for (int a = 0; a < iface.num_altsetting; ++a) {
      const auto &v = iface.altsetting[a];
      if (v.bAlternateSetting)
        continue;
      Interface port{config->bConfigurationValue, v.bInterfaceNumber,   0,
                     v.bInterfaceClass,           v.bInterfaceSubClass, v.bInterfaceProtocol};
      for (int n = 0; n < v.bNumEndpoints; n++) {
        const auto &e = v.endpoint[n];
        if ((e.bmAttributes & 3) != LIBUSB_TRANSFER_TYPE_INTERRUPT)
          continue;
        if (e.bEndpointAddress & LIBUSB_ENDPOINT_IN) {
          if (port.in)
            return 0;
          port.in = e.bEndpointAddress;
          port.size = e.wMaxPacketSize & 2047;
        } else
          port.out = e.bEndpointAddress;
      }
      if (!gip().match(port))
        continue;
      if (selected)
        return 0;
      selected = port.in;
      *ifaceNumber = port.number;
      *output = port.out;
    }
  }
  return selected;
}
} // namespace

extern "C" void udc_configure(libusb_device *dev, udc_input_filter *filter, unsigned char *ifaceNumber,
                              unsigned char *output) {
  *filter = {};
  try {
    libusb_device_descriptor d{};
    if (libusb_get_device_descriptor(dev, &d) != 0)
      return;
    Dl_info info{};
    if (!dladdr(reinterpret_cast<const void *>(&udc_configure), &info) || !info.dli_fname)
      return;
    const auto binary = std::filesystem::canonical(info.dli_fname);
    Profiles profiles(catalog::directory(binary, catalog::Location::UsbAdapter));
    ControllerDescriptor controller;
    controller.protocol = Protocol::Gip;
    auto &id = controller.identity;
    id.vid = d.idVendor;
    id.pid = d.idProduct;
    if (!profiles.allows(controller))
      return;
    auto route = profiles.routes.at({id.vid, id.pid});
    if (route == VirtualProfile::MonitorOnly || route == VirtualProfile::NativePassthrough)
      return;
    identify(id, libusb_get_session_data(dev));
    int gain = localCompensation(id);
    auto config = profiles.settings.at({id.vid, id.pid});
    bool custom = loadPreferences(id, config);
    if (!gain && !custom && !std::getenv(pulso::env::share))
      return;
    auto ep = gipEndpoint(dev, ifaceNumber, output);
    if (!ep)
      return;
    auto radii = config.calibration.stickRadii;
    *filter = {ep, gain, radii[0], radii[1], {}, static_cast<unsigned char>(custom), {}, {}};
    std::copy(config.calibration.travel.begin(), config.calibration.travel.end(), filter->travel);
    std::copy(config.calibration.triggerCurve.begin(), config.calibration.triggerCurve.end(),
              filter->trigger_curve);
    if (custom)
      std::copy(config.buttonMap.begin(), config.buttonMap.end(), filter->mapping);
    std::fprintf(stderr, usbTrace::calibrated, id.vid, id.pid, ep, gain);
  } catch (...) {
    std::fputs(usbTrace::unavailable, stderr);
  }
}
