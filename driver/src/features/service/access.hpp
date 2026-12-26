#pragma once
#include <stdexcept>

struct MissingHIDPermission final : std::runtime_error {
  using std::runtime_error::runtime_error;
};

void requireVirtualHid();
