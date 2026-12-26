#pragma once
#include "native.hpp"

namespace hid {
enum class Capture { Lab, Center, Circle };
void capture(const Native::Pad &pad, const std::string &registry, Capture mode);
} // namespace hid
