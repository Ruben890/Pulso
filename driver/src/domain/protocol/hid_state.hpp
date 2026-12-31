#pragma once
#include "hid_descriptor.hpp"
#include <algorithm>

namespace hid {
class StateReader {
  bool rotations;
  bool xbox;
  ControllerState current;
  std::array<uint64_t, 256> held{};
  std::vector<uint8_t> reports;

  int button(unsigned usage) const {
    if (!xbox)
      return usage && usage <= 64 ? int(usage) - 1 : -1;
    // Xbox BLE uses the HID button numbers with gaps for C and Z.
    constexpr std::array<int, 16> mapping{-1, 0, 1, -1, 2, 3, -1, 4, 5, -1, -1, 9, 8, -1, 6, 7};
    return usage < mapping.size() ? mapping[usage] : -1;
  }

public:
  StateReader(const Layout &layout, bool microsoft)
      : rotations(std::any_of(layout.fields.begin(), layout.fields.end(),
                              [](const Field &f) { return f.usage == 0x10033; })),
        xbox(microsoft) {
    for (size_t id = 0; id < layout.bits.size(); ++id)
      if (layout.bits[id])
        reports.push_back(uint8_t(id));
  }

  std::optional<ControllerState> decode(const Layout &layout, uint32_t id, std::span<const uint8_t> data,
                                        bool sticksOnly = false) {
    if (id >= layout.bits.size() || !layout.bits[id] ||
        data.size() != (layout.bits[id] + 7) / 8 + unsigned(id != 0))
      return {};
    auto next = current;
    next.buttons = 0;
    bool changed = false;
    uint64_t selected = 0;
    for (const auto &array : layout.arrays) {
      if (array.first.id != id)
        continue;
      auto maskFor = [&](uint32_t usage) -> uint64_t {
        if ((usage >> 16) != 9)
          return 0;
        auto index = button(usage & 0xffff);
        if (index < 0)
          return 0;
        return (uint64_t{1} << index);
      };
      uint64_t mask = 0;
      for (auto usage : array.usages)
        mask |= maskFor(usage);
      if (!mask)
        continue;
      if (!array.visit(data, [&](uint32_t usage) { selected |= maskFor(usage); }))
        return {};

      changed = true;
    }

    unsigned axes = 0;
    for (const auto &f : layout.fields) {
      if (f.id != id || f.relative)
        continue;
      auto value = f.read(data);
      if (!value)
        return {};
      const auto u = f.usage;
      if ((u >> 16) == 9) {
        int index = button(u & 0xffff);
        if (index < 0)
          continue;
        auto mask = (uint64_t{1} << index);
        if (*value)
          next.buttons |= mask;

      } else if (u == 0x10039) {
        auto direction = *value - f.minimum;
        next.hat = direction >= 0 && direction < 8 ? uint8_t(direction) : 8;
      } else if (u == 0xc0224 && xbox) {
        if (*value)
          next.buttons |= 512;
        else
          next.buttons &= ~uint64_t{512};
      } else {
        if (f.maximum <= f.minimum || *value < f.minimum || *value > f.maximum)
          continue;
        const auto range = f.maximum - f.minimum;
        auto scale = [&](int64_t top) { return ((*value - f.minimum) * top + range / 2) / range; };
        if (u == 0x200c5 || u == 0x200c4 || (rotations && (u == 0x10032 || u == 0x10035))) {
          next.triggers[u == 0x200c4 || u == 0x10035] = uint16_t(scale(1023));
        } else {
          int axis = -1;
          if (u == 0x10030)
            axis = 0;
          if (u == 0x10031)
            axis = 1;
          if (u == (rotations ? 0x10033u : 0x10032u))
            axis = 2;
          if (u == (rotations ? 0x10034u : 0x10035u))
            axis = 3;
          if (axis < 0)
            continue;
          auto scaled = scale(65535);
          next.axes[axis] = int16_t(axis % 2 ? 32767 - scaled : scaled - 32768);
          axes |= 1u << axis;
        }
      }
      changed = true;
    }
    if (!changed || (sticksOnly && axes != 15))
      return {};
    held[id] = next.buttons | selected;
    for (auto report : reports)
      next.buttons |= held[report];
    current = next;
    return current;
  }
};
} // namespace hid
