#pragma once
#include "features/profiles/profiles.hpp"
#include "infrastructure/hid/native.hpp"
#include <libusb-1.0/libusb.h>

struct Device {
  libusb_device *usb;
  ControllerDescriptor d;
  Json info = object();
  IOHIDDeviceRef native{};
};

struct Inventory {
  libusb_device **list{};
  Native native;
  std::vector<Device> devices;
  Inventory(const Profiles &);
  ~Inventory();
  Device &find(const std::string &);
};

void check(int);
