#pragma once
#include "domain/protocol/switch_command.hpp"
#include "native.hpp"

namespace hid {
void requestSwitch(const Native::Pad &pad, nintendo::Command command, uint8_t value);
}
