#pragma once
#include <libusb-1.0/libusb.h>

void check(int);

class UsbContext {
public:
  UsbContext() { check(libusb_init_context(nullptr, nullptr, 0)); }

  UsbContext(const UsbContext &) = delete;
  UsbContext &operator=(const UsbContext &) = delete;

  ~UsbContext() { libusb_exit(nullptr); }
};
