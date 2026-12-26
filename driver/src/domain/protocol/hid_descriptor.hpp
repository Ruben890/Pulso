#pragma once
#include "domain/model.hpp"
#include <algorithm>
#include <optional>
#include <span>

namespace hid {
struct Field {
  uint32_t usage, offset, width, id;
  int64_t minimum, maximum, physicalMin, physicalMax;
  bool relative;

  std::optional<int64_t> read(std::span<const uint8_t> report) const {
    if (!width || width > 32 || id > 255 || offset > 65536 - width)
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

struct SelectorArray {
  Field first;
  unsigned count;
  std::vector<uint32_t> usages;
  bool nullState;

  template <class Emit> bool visit(std::span<const uint8_t> report, Emit emit) const {
    auto slot = first;
    for (unsigned i = 0; i < count; ++i, slot.offset += slot.width) {
      auto raw = slot.read(report);
      if (!raw)
        return false;
      if (*raw < slot.minimum || *raw > slot.maximum) {
        if (nullState)
          continue;
        return false;
      }
      auto index = size_t(*raw - slot.minimum);
      if (index >= usages.size())
        return false;
      if (usages[index] & 0xffff)
        emit(usages[index]);
    }
    return true;
  }
};

struct Layout {
  std::vector<SelectorArray> arrays;
  std::array<unsigned, 256> outputBits{}, featureBits{};
  std::vector<Field> fields;
  std::array<unsigned, 256> bits{};
  ControllerCapabilities capabilities{};
};

struct Globals {
  uint32_t page{}, width{}, count{}, id{};
  int64_t minimum{}, maximum{}, physicalMin{}, physicalMax{};
};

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

inline std::optional<Layout> parse(std::span<const uint8_t> bytes) {
  if (bytes.size() > 65535)
    return {};
  Globals g;
  std::vector<Globals> stack;
  std::vector<uint32_t> usages;
  std::optional<uint32_t> first;
  Layout out;
  unsigned depth = 0;
  size_t selectors = 0, slots = 0;
  bool pad = false, numbered = false;
  while (!bytes.empty()) {
    auto prefix = bytes[0];
    unsigned n = prefix & 3;
    if (n == 3)
      n = 4;
    if (prefix == 254 || bytes.size() < n + 1)
      return {};
    uint32_t value = 0;
    for (unsigned i = 0; i < n; i++)
      value |= uint32_t(bytes[i + 1]) << (8 * i);
    bytes = bytes.subspan(n + 1);
    int64_t signedValue = value;
    if (n && (value & (1u << (8 * n - 1))))
      signedValue -= int64_t{1} << (8 * n);
    auto usage = n == 4 ? value : (g.page << 16) | value;
    switch (Item(prefix & 252)) {
    case Item::Page:
      if (value > 65535)
        return {};
      g.page = value;
      break;
    case Item::Min:
      g.minimum = signedValue;
      break;
    case Item::Max:
      g.maximum = g.minimum < 0 ? signedValue : int64_t(value);
      break;
    case Item::PhysicalMin:
      g.physicalMin = signedValue;
      break;
    case Item::PhysicalMax:
      g.physicalMax = g.physicalMin < 0 ? signedValue : int64_t(value);
      break;
    case Item::Size:
      g.width = value;
      break;
    case Item::Count:
      g.count = value;
      break;
    case Item::Id:
      if (n != 1 || !value || out.bits[0] || out.outputBits[0] || out.featureBits[0])
        return {};
      numbered = true;
      g.id = value;
      break;
    case Item::Push:
      if (stack.size() >= 32)
        return {};
      stack.push_back(g);
      break;
    case Item::Pop:
      if (stack.empty())
        return {};
      g = stack.back();
      stack.pop_back();
      break;
    case Item::Usage:
      if (usages.size() >= 1024)
        return {};
      usages.push_back(usage);
      break;
    case Item::UsageMin:
      if (first)
        return {};
      first = usage;
      break;
    case Item::UsageMax:
      if (!first || (usage >> 16) != (*first >> 16) || usage < *first ||
          usage - *first >= 1024 - usages.size())
        return {};
      for (unsigned i = 0; i <= usage - *first; i++)
        usages.push_back(*first + i);
      first.reset();
      break;
    case Item::Collection:
      if (first)
        return {};
      if (!depth)
        pad = value == 1 && !usages.empty() && (usages.front() == 0x10004 || usages.front() == 0x10005);
      if (++depth > 32)
        return {};
      break;
    case Item::End:
      if (!depth)
        return {};
      if (!--depth)
        pad = false;
      break;
    case Item::Feature:
    case Item::Output: {
      if (first || !depth || !g.width || !g.count || g.width > 32 || g.count > 1024 || (numbered && !g.id))
        return {};
      auto &bits = (Item(prefix & 252) == Item::Output ? out.outputBits : out.featureBits)[g.id];
      bits += g.width * g.count;
      if (bits > 65536)
        return {};
      break;
    }
    case Item::Input: {
      if (first || !depth || !g.width || g.width > 32 || !g.count || g.count > 1024 || (numbered && !g.id))
        return {};
      auto &offset = out.bits[g.id];
      if (offset + g.width * g.count > 65536)
        return {};
      if (pad && !(value & 1) && !usages.empty()) {
        if (g.maximum < g.minimum || g.physicalMax < g.physicalMin)
          return {};
        const auto limit = int64_t{1} << (g.width - unsigned(g.minimum < 0));
        if (g.maximum >= limit || g.minimum < -limit)
          return {};
      }
      if (pad && !(value & 7) && !usages.empty()) {
        selectors += usages.size();
        slots += g.count;
        if (selectors > 1024 || slots > 1024)
          return {};
        for (auto u : usages)
          out.capabilities.buttons += (u >> 16) == 9 && (u & 0xffff);
        out.arrays.push_back(
            {{0, offset, g.width, g.id, g.minimum, g.maximum, g.physicalMin, g.physicalMax, false},
             g.count,
             usages,
             bool(value & 64)});
      }
      if (pad && (value & 3) == 2 && !usages.empty()) {
        if (g.maximum < g.minimum || out.fields.size() + g.count > 1024)
          return {};
        for (unsigned i = 0; i < g.count; i++) {
          auto u = usages[std::min<size_t>(i, usages.size() - 1)];
          out.fields.push_back({u, offset + i * g.width, g.width, g.id, g.minimum, g.maximum, g.physicalMin,
                                g.physicalMax, bool(value & 4)});
          auto &c = out.capabilities;
          c.buttons += (u >> 16) == 9;
          c.axes += u >= 0x10030 && u <= 0x10038;
          c.hat |= u == 0x10039;
        }
      }
      offset += g.width * g.count;
      break;
    }
    default:
      break;
    }
    if (!(prefix & 12)) {
      usages.clear();
      first.reset();
    }
  }
  if (first || !usages.empty() || depth || !stack.empty() || (out.fields.empty() && out.arrays.empty()))
    return {};
  out.capabilities.evidence = Evidence::Detected;
  return out;
}
} // namespace hid
