#include "bridge.hpp"
#include "const/errors.hpp"
#include <stdexcept>

Bytes descriptor(ControllerCapabilities c, bool vibration) {
  if (c.buttons < 1 || c.buttons > 64 || c.axes != 4 || c.triggers != 2 || !c.hat)
    throw std::invalid_argument(pulso::hidErrors::unsupportedHidLayout);
  uint8_t n = c.buttons;
  Bytes b{5, 1, 9, 5, 161, 1, 133, 1, 5, 9, 25, 1, 41, n, 21, 0, 37, 1, 117, 1, 149, n, 129, 2};
  const unsigned width = n <= 16 ? 16 : 64;
  if (n < width)
    b.insert(b.end(), {149, uint8_t(width - n), 129, 3});
  // Neutral hat is 8. Two sticks use X/Y and Rx/Ry. Triggers use Z/Rz.
  b.insert(b.end(), {5,  1,   9, 57,  37, 7, 53, 0, 70, 59, 1,  101, 20,  117, 4,   149, 1,   129, 66,  129,
                     3,  101, 0, 69,  0,  9, 48, 9, 49, 9,  51, 9,   52,  22,  0,   128, 38,  255, 127, 117,
                     16, 149, 4, 129, 2,  9, 50, 9, 53, 21, 0,  38,  255, 3,   149, 2,   129, 2,   192});
  if (vibration) {
    b.pop_back();
    // Vendor page, report 2: left and right percentages, duration in GIP ticks.
    b.insert(b.end(), {6, 0,   255, 133, 2, 9, 1, 9,  2,  21,  0, 37,  100, 117,
                       8, 149, 2,   145, 2, 9, 3, 37, 50, 149, 1, 145, 2,   192});
  }
  return b;
}

HidInput encode(ControllerState s, int buttons) {
  if (buttons < 1 || buttons > 64)
    throw std::invalid_argument(pulso::hidErrors::invalidHidButtonCount);
  HidInput b(buttons > 16);
  b[0] = 1;
  if (buttons < 64)
    s.buttons &= (uint64_t{1} << buttons) - 1;
  size_t offset = 1;
  for (int i = 0; i < (buttons > 16 ? 8 : 2); ++i)
    b[offset++] = uint8_t(s.buttons >> (8 * i));
  b[offset++] = s.hat;
  auto push = [&](uint16_t v) {
    b[offset++] = v;
    b[offset++] = v >> 8;
  };
  for (int i = 0; i < 4; i++) {
    int v = s.axes[i];
    if (i % 2 && v)
      v = -std::max(v, -32767);
    push(v);
  }
  for (auto t : s.triggers)
    push(t);
  return b;
}
