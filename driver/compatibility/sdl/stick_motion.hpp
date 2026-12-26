#pragma once
#include "pulso_motion_state.h"
#include <algorithm>
#include <array>
#include <charconv>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <numbers>
#include <string_view>

namespace stickmotion {
struct Mapping {
  uint64_t session{};
  unsigned side{}, speed{}, deadzone{}, flags{}, chord{};

  unsigned verticalSpeed{};

  enum Flag : unsigned {
    InvertX = 1,
    InvertY = 2,
    Square = 4,
    Toggle = 8,
    Vertical = 16,
    Smooth = 32,
    Consume = 64
  };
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
        entry.flags > 127 || !field(entry.chord, (entry.flags & Mapping::Vertical) ? ',' : ';') ||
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

inline void smooth(PulsoMotionState &state, float *out, uint64_t now) noexcept {
  const auto elapsed = now - state.timestamp;
  if (state.timestamp && elapsed < 100000 && (out[0] != 0.0f || out[1] != 0.0f)) {
    const auto keep = float(std::exp(-double(elapsed) / 25000.0));
    for (int i = 0; i < 2; ++i)
      out[i] += (state.previous[i] - out[i]) * keep;
  }
  state.timestamp = now;
  std::copy_n(out, 2, state.previous);
}

inline bool axes(const Mapping &m, double x, double y, unsigned buttons, PulsoMotionState &history,
                 float *out) noexcept {
  std::fill_n(out, 3, 0.f);
  if (history.flags != m.flags || history.chord != m.chord || history.side != m.side) {
    history = {};
    history.flags = m.flags;
    history.chord = m.chord;
    history.side = m.side;
  }
  auto &state = history.latch;
  bool active = (buttons & m.chord) == m.chord;
  if (m.flags & Mapping::Toggle) {
    constexpr uint8_t held = 1, latched = 2;
    if (active && !(state & held))
      state ^= latched;
    state = (state & latched) | (active ? held : 0);
    active = state & latched;
  }
  if (!active) {
    history.timestamp = 0;
    return false;
  }
  double distance = std::hypot(x, y), dead = m.deadzone / 100.0;
  if (distance <= dead) {
    history.timestamp = 0;
    return true;
  }
  double fraction = (std::min(distance, 1.0) - dead) / (1 - dead);
  if (m.flags & Mapping::Square)
    fraction *= fraction;
  double scale = fraction * std::numbers::pi / (180 * distance);
  // SDL gyro uses pitch around X and yaw around Y, in radians per second.
  auto vertical = (m.flags & Mapping::Vertical) ? m.verticalSpeed : m.speed;
  out[0] = float((m.flags & Mapping::InvertY ? -y : y) * scale * vertical);
  out[1] = float((m.flags & Mapping::InvertX ? -x : x) * scale * m.speed);
  if (m.flags & Mapping::Smooth) {
    const auto time = std::chrono::steady_clock::now().time_since_epoch();
    smooth(history, out, std::chrono::duration_cast<std::chrono::microseconds>(time).count());
  }
  return true;
}

inline void sample(const Mapping &m, uint8_t *data, PulsoMotionState &history, float *out) noexcept {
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
  if (axes(m, x, y, buttons, history, out) && (m.flags & Mapping::Consume)) {
    // Only the selected stick in the game-local copy of the validated Xbox BLE packet.
    data[offset] = data[offset + 2] = 0;
    data[offset + 1] = data[offset + 3] = 128;
  }
}
} // namespace stickmotion
