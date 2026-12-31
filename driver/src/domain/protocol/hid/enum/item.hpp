#pragma once
#include <cstdint>

namespace hid {
enum class Item : uint8_t {
  Page = 4,
  Usage = 8,
  Min = 20,
  UsageMin = 24,
  Max = 36,
  UsageMax = 40,
  PhysicalMin = 52,
  PhysicalMax = 68,
  Output = 144,
  Feature = 176,
  Size = 116,
  Input = 128,
  Id = 132,
  Count = 148,
  Collection = 160,
  Push = 164,
  Pop = 180,
  End = 192
};
} // namespace hid
