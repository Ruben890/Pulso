#pragma once
#include "domain/model.hpp"
#include "infrastructure/json/json.hpp"
#include <IOKit/hid/IOHIDManager.h>

struct Native {
  IOHIDManagerRef manager = IOHIDManagerCreate(nullptr, 0);

  struct Pad {
    int vid, pid, location;
    Protocol kind;
    bool published;
    Json info;
    IOHIDDeviceRef handle;
    bool bluetooth;
    std::string serial;
  };

  std::vector<Pad> pads;
  Native();
  ~Native();
  void status(bool published);
  void appendBluetooth(Json list) const;
};

int identify(ControllerIdentity &, uint64_t);
void observe(IOHIDDeviceRef, bool);
