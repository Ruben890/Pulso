#pragma once
#include "domain/haptics.hpp"
#include "domain/model.hpp"
#include "infrastructure/json/json.hpp"
#include <IOKit/hid/IOHIDManager.h>
#include <memory>

struct Native {
private:
  using Owner = std::unique_ptr<const void, decltype(&CFRelease)>;
  Owner managerOwner{IOHIDManagerCreate(nullptr, 0), CFRelease};
  Owner snapshot{nullptr, CFRelease};

public:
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

  void status(bool published);
  void appendBluetooth(Json list) const;
};

int identify(ControllerIdentity &, uint64_t);
void observe(IOHIDDeviceRef, bool, int vid = 0, int pid = 0, bool bluetooth = false);

void testBluetoothPulse(const Native::Pad &, const std::string &, const haptics::Effect *effect = nullptr);
