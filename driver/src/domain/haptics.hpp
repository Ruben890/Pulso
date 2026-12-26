#pragma once
#include <array>
#include <charconv>
#include <cstdint>
#include <optional>
#include <span>
#include <string_view>

namespace haptics {
struct Capabilities {
  bool rumble{}, triggers{};
};

struct Effect {
  unsigned low{}, high{}, left{}, right{}, milliseconds{}, repeats{};

  bool valid(Capabilities caps) const {
    return (low || high || left || right) && (caps.rumble || (!low && !high)) &&
           (caps.triggers || (!left && !right)) && low <= 100 && high <= 100 && left <= 100 && right <= 100 &&
           milliseconds >= 50 && milliseconds <= 1000 && repeats >= 1 && repeats <= 3;
  }
};

inline std::optional<Effect> parse(std::span<const std::string_view> args, Capabilities caps) {
  Effect effect;
  std::array fields{&effect.low,   &effect.high,         &effect.left,
                    &effect.right, &effect.milliseconds, &effect.repeats};
  if (args.size() != fields.size())
    return {};
  for (size_t i = 0; i < fields.size(); ++i) {
    auto arg = args[i];
    if (arg.empty() || arg.size() > 4)
      return {};
    auto end = arg.data() + arg.size();
    auto result = std::from_chars(arg.data(), end, *fields[i]);
    if (result.ec != std::errc{} || result.ptr != end)
      return {};
  }
  if (!effect.valid(caps))
    return {};
  return effect;
}

constexpr uint8_t scale(unsigned value, unsigned power) { return uint8_t((value * power + 50) / 100); }

constexpr unsigned intensity(unsigned percent) { return percent * 65535u / 100; }
} // namespace haptics
