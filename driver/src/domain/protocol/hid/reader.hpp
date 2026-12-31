#pragma once
#include "const/limits.hpp"
#include "model/short_item.hpp"
#include <array>
#include <optional>
#include <span>

namespace hid::descriptor {
inline std::optional<ShortItem> read(std::span<const uint8_t> &bytes) {
  if (bytes.empty())
    return std::nullopt;
  const auto prefix = bytes.front();
  constexpr std::array<unsigned, 4> sizes{0, 1, 2, 4};
  const auto size = sizes[prefix & 3];
  if (prefix == limits::longPrefix || bytes.size() < size + 1)
    return std::nullopt;
  uint32_t value = 0;
  for (unsigned i = 0; i < size; ++i)
    value |= uint32_t(bytes[i + 1]) << (8 * i);
  bytes = bytes.subspan(size + 1);
  int64_t signedValue = value;
  if (size && (value & (1u << (8 * size - 1))))
    signedValue -= int64_t{1} << (8 * size);
  return ShortItem{static_cast<Item>(prefix & limits::tagMask), size, value, signedValue};
}
} // namespace hid::descriptor
