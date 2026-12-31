#pragma once
#include "collections.hpp"
#include "global_items.hpp"
#include "local_items.hpp"
#include "reports.hpp"
#include <array>

namespace hid::descriptor {
using Handler = bool (*)(Context &, ShortItem);

constexpr size_t index(Item kind) { return static_cast<uint8_t>(kind) >> 2; }

inline constexpr auto handlers = [] {
  std::array<Handler, 64> table{};
  table[index(Item::Page)] = page;
  table[index(Item::Min)] = minimum<&Globals::minimum>;
  table[index(Item::Max)] = maximum<&Globals::minimum, &Globals::maximum>;
  table[index(Item::PhysicalMin)] = minimum<&Globals::physicalMin>;
  table[index(Item::PhysicalMax)] = maximum<&Globals::physicalMin, &Globals::physicalMax>;
  table[index(Item::Size)] = assign<&Globals::width>;
  table[index(Item::Count)] = assign<&Globals::count>;
  table[index(Item::Id)] = reportId;
  table[index(Item::Push)] = push;
  table[index(Item::Pop)] = pop;
  table[index(Item::Usage)] = usage;
  table[index(Item::UsageMin)] = beginRange;
  table[index(Item::UsageMax)] = endRange;
  table[index(Item::Collection)] = beginCollection;
  table[index(Item::End)] = endCollection;
  table[index(Item::Input)] = report<&Layout::bits>;
  table[index(Item::Output)] = report<&Layout::outputBits>;
  table[index(Item::Feature)] = report<&Layout::featureBits>;
  return table;
}();

inline bool apply(Context &state, ShortItem item) {
  const auto handler = handlers[index(item.kind)];
  if (handler && !handler(state, item))
    return false;
  // Unknown main items consume local usages too.
  if (!(static_cast<uint8_t>(item.kind) & limits::typeMask))
    state.clearLocal();
  return true;
}
} // namespace hid::descriptor
