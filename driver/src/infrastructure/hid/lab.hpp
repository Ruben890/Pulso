#pragma once
#include "enum/capture.hpp"
#include "native.hpp"

namespace hid {
void capture(const Native::Pad &pad, const std::string &registry, Capture mode);
} // namespace hid
