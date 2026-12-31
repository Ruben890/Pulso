#pragma once
#include "const/limits.hpp"
#include <optional>
#include <span>

namespace hid {
struct Field {
  uint32_t usage, offset, width, id;
  int64_t minimum, maximum, physicalMin, physicalMax;
  bool relative;

  std::optional<int64_t> read(std::span<const uint8_t> report) const {
    if (!width || width > descriptor::limits::maxWidth || id >= descriptor::limits::reportIds ||
        offset > descriptor::limits::maxBits - width)
      return {};
    if (id) {
      if (report.empty() || report.front() != id)
        return {};
      report = report.subspan(1);
    }
    if (report.size() < (offset + width + 7) / 8)
      return {};
    int64_t value = 0;
    for (unsigned i = 0; i < width; i++) {
      auto bit = offset + i;
      value |= int64_t((report[bit / 8] >> (bit % 8)) & 1) << i;
    }
    if (minimum < 0 && (value & (int64_t{1} << (width - 1))))
      value -= int64_t{1} << width;
    return value;
  }
};
} // namespace hid
