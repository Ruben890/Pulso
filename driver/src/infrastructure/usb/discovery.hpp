#pragma once
#include "features/profiles/profiles.hpp"
#include "infrastructure/hid/native.hpp"
#include <libusb-1.0/libusb.h>
#include <memory>

struct Device {
  libusb_device *usb;
  ControllerDescriptor d;
  Json info = object();
  IOHIDDeviceRef native{};
};

struct Inventory {
private:
  struct ReleaseList {
    void operator()(libusb_device **devices) const noexcept { libusb_free_device_list(devices, 1); }
  };

  std::unique_ptr<libusb_device *, ReleaseList> retained;

public:
  Native native;
  std::vector<Device> devices;
  Inventory(const Profiles &);

  Device &find(const std::string &);
};

void check(int);
