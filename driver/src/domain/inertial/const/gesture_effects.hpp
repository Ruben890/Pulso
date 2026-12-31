#pragma once
#include "../enum/gesture_kind.hpp"
#include "../model/gesture_frame.hpp"
#include "../orientation.hpp"
#include <array>
#include <cmath>

namespace inertial {
using Effect = void (*)(Sample &, GestureFrame);

constexpr size_t gestureIndex(Gesture gesture) { return static_cast<uint8_t>(gesture); }

inline constexpr auto effects = [] {
  std::array<Effect, gestureIndex(Gesture::Center) + 1> table{};
  table[gestureIndex(Gesture::Shake)] = [](Sample &s, GestureFrame f) {
    s.acceleration[0] += f.strength * std::sin(f.angle);
  };
  table[gestureIndex(Gesture::Forward)] = [](Sample &s, GestureFrame f) { s.gyro[0] -= f.speed; };
  table[gestureIndex(Gesture::Back)] = [](Sample &s, GestureFrame f) { s.gyro[0] += f.speed; };
  table[gestureIndex(Gesture::Pitch)] = table[gestureIndex(Gesture::Back)];
  table[gestureIndex(Gesture::Left)] = [](Sample &s, GestureFrame f) { s.gyro[2] += f.speed; };
  table[gestureIndex(Gesture::Right)] = [](Sample &s, GestureFrame f) { s.gyro[2] -= f.speed; };
  table[gestureIndex(Gesture::Roll)] = table[gestureIndex(Gesture::Right)];
  table[gestureIndex(Gesture::Turn)] = [](Sample &s, GestureFrame f) { s.gyro[1] += f.speed; };
  table[gestureIndex(Gesture::Up)] = [](Sample &s, GestureFrame f) { s.acceleration[1] += f.strength; };
  table[gestureIndex(Gesture::Down)] = [](Sample &s, GestureFrame f) { s.acceleration[1] -= f.strength; };
  table[gestureIndex(Gesture::Circle)] = [](Sample &s, GestureFrame f) {
    s.acceleration[0] += f.strength * std::cos(f.angle);
    s.acceleration[2] += f.strength * std::sin(f.angle);
  };
  table[gestureIndex(Gesture::Oscillate)] = [](Sample &s, GestureFrame f) {
    s.gyro[2] += f.speed * std::sin(f.angle);
  };
  table[gestureIndex(Gesture::Throw)] = [](Sample &s, GestureFrame f) {
    s.gyro[0] -= f.speed;
    s.acceleration[2] -= f.strength;
  };
  table[gestureIndex(Gesture::Alternate)] = [](Sample &s, GestureFrame f) {
    s.acceleration[1] += f.strength * std::sin(f.angle);
  };
  return table;
}();
} // namespace inertial
