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
  };

  std::vector<Pad> pads;
  Native();
  ~Native();
  void status(bool published);
};

int identify(ControllerIdentity &, uint64_t);
void observe(IOHIDDeviceRef, bool);
