#pragma once
#include <algorithm>
#include <array>
#include <charconv>
#include <cmath>
#include <cstdint>
#include <numbers>
#include <string_view>

namespace stickmotion {
struct Mapping {
  uint64_t session{};
  unsigned side{}, speed{}, deadzone{}, flags{}, chord{};

  unsigned verticalSpeed{};

  enum Flag : unsigned { InvertX = 1, InvertY = 2, Square = 4, Toggle = 8, Vertical = 16 };
};

using Table = std::array<Mapping, 16>;

inline Table parse(std::string_view text) noexcept {
  Table table{};
  if (text.size() > 1024)
    return {};
  for (auto &entry : table) {
    if (text.empty())
      break;
    auto field = [&](auto &value, char delimiter = ',') {
      const auto end = text.data() + text.size();
      auto result = std::from_chars(text.data(), end, value);
      if (result.ec != std::errc{} || result.ptr == end || *result.ptr != delimiter)
        return false;
      text.remove_prefix(result.ptr - text.data() + 1);
      return true;
    };
    uint64_t key{};
    if (!field(key) || !key || !field(entry.side) || entry.side > 1 || !field(entry.speed) || !entry.speed ||
        entry.speed > 720 || !field(entry.deadzone) || entry.deadzone > 80 || !field(entry.flags) ||
        entry.flags > 31 || !field(entry.chord, (entry.flags & Mapping::Vertical) ? ',' : ';') ||
        entry.chord > 1023 || ((entry.flags & Mapping::Toggle) && !entry.chord))
      return {};
    if ((entry.flags & Mapping::Vertical) &&
        (!field(entry.verticalSpeed, ';') || !entry.verticalSpeed || entry.verticalSpeed > 720))
      return {};
    for (auto &other : table)
      if (other.session == key)
        return {};
    entry.session = key;
  }
  return text.empty() ? table : Table{};
}

inline void axes(const Mapping &m, double x, double y, unsigned buttons, uint8_t &state,
                 float *out) noexcept {
  std::fill_n(out, 3, 0.f);
  bool active = (buttons & m.chord) == m.chord;
  if (m.flags & Mapping::Toggle) {
    constexpr uint8_t held = 1, latched = 2;
    if (active && !(state & held))
      state ^= latched;
    state = (state & latched) | (active ? held : 0);
    active = state & latched;
  }
  if (!active)
    return;
  double distance = std::hypot(x, y), dead = m.deadzone / 100.0;
  if (distance <= dead)
    return;
  double fraction = (std::min(distance, 1.0) - dead) / (1 - dead);
  if (m.flags & Mapping::Square)
    fraction *= fraction;
  double scale = fraction * std::numbers::pi / (180 * distance);
  // SDL gyro uses pitch around X and yaw around Y, in radians per second.
  auto vertical = (m.flags & Mapping::Vertical) ? m.verticalSpeed : m.speed;
  out[0] = float((m.flags & Mapping::InvertY ? -y : y) * scale * vertical);
  out[1] = float((m.flags & Mapping::InvertX ? -x : x) * scale * m.speed);
}

inline void sample(const Mapping &m, const uint8_t *data, uint8_t &state, float *out) noexcept {
  std::fill_n(out, 3, 0.f);
  auto word = [&](int i) { return data[i] | (data[i + 1] << 8); };
  constexpr std::array<unsigned, 10> bits{0, 1, 3, 4, 6, 7, 13, 14, 11, 10};
  unsigned buttons = 0;
  for (unsigned i = 0; i < bits.size(); ++i)
    if (word(14) & (1 << bits[i]))
      buttons |= 1u << i;
  if (data[16] & 1)
    buttons |= 512;
  int offset = m.side ? 5 : 1;
  double x = (word(offset) - 32768) / 32768.0;
  double y = (32767 - word(offset + 2)) / 32768.0;
  axes(m, x, y, buttons, state, out);
}
} // namespace stickmotion
