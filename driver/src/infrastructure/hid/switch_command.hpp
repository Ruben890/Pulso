#pragma once
#include "domain/protocol/switch_command.hpp"
#include "domain/protocol/switch_imu.hpp"
#include "native.hpp"

namespace hid {
nintendo::Calibration factoryScale(const Native::Pad &pad) noexcept;

std::optional<nintendo::Calibration> requestSwitch(const Native::Pad &pad, nintendo::Command command,
                                                   uint8_t value);
} // namespace hid
