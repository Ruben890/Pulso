#pragma once

namespace stickmotion {
enum Flag : unsigned {
  InvertX = 1,
  InvertY = 2,
  Square = 4,
  Toggle = 8,
  Vertical = 16,
  Smooth = 32,
  Consume = 64
};
} // namespace stickmotion
