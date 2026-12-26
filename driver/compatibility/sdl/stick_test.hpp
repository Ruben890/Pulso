#pragma once
#include "stick_motion.hpp"
#include <cassert>
#include <cstdlib>
extern "C" bool pulso_stick_sensor(const char *, uint8_t *, int, PulsoMotionState *, float *) noexcept;

extern "C" bool pulso_axes_sensor(const char *, const int16_t *, unsigned, PulsoMotionState *,
                                  float *) noexcept;

inline void stickTests() {
  for (auto text : {"0,1,180,12,0,0;", "9,2,1,1,1,1;", "9,0,720,81,0,1;", "9,0,180,0,8,0;",
                    "9,0,180,0,0,0;9,0,180,0,0,0;", "1,1,180,0,0,0;x"})
    assert(!stickmotion::parse(text)[0].session);
  assert(!setenv("PULSO_STICK_V1", "41,1,180,0,8,1;42,1,180,0,5,0;", 1));
  for (auto invalid : {"41,1,180,0,16,0;", "41,1,180,0,16,0,0;", "41,1,180,0,16,0,721;"})
    assert(!stickmotion::parse(invalid)[0].session);
  auto split = stickmotion::parse("41,1,180,0,16,0,90;42,0,180,0,0,0;");
  assert(split[1].session == 42);
  PulsoMotionState latch{}, other{};
  float vertical[3]{};
  stickmotion::axes(split[0], 0, 1, 0, latch, vertical);
  assert(vertical[0] > 1.57 && vertical[0] < 1.58);
  stickmotion::axes(split[0], 1, 0, 0, latch, vertical);
  assert(vertical[1] > 3.14 && vertical[1] < 3.15);
  std::array<uint8_t, 17> raw{1, 0, 128, 255, 127, 0, 192, 255, 127};
  PulsoMotionState history{};
  float out[3]{};
  stickmotion::smooth(history, out, 1);
  out[0] = 1;
  stickmotion::smooth(history, out, 25001);
  assert(out[0] > 0.63 && out[0] < 0.64);
  out[0] = 0;
  stickmotion::smooth(history, out, 25002);
  assert(out[0] == 0);
  auto copy = raw;
  const auto consume = stickmotion::parse("41,1,180,0,64,1;")[0];
  stickmotion::sample(consume, copy.data(), history, out);
  assert(copy == raw);
  copy[14] = 1;
  stickmotion::sample(consume, copy.data(), history, out);
  assert(copy[6] == 128 && copy[14] == 1 && copy[4] == raw[4] && out[1] > 1.57);
  std::array<int16_t, 4> axes{0, 0, 16384, 0};
  assert(!pulso_axes_sensor("DevSrvsID:43", axes.data(), 0, &other, out));
  assert(pulso_axes_sensor("DevSrvsID:42", axes.data(), 0, &other, out));
  assert(out[1] < -0.78 && out[1] > -0.79);
  auto run = [&] {
    assert(pulso_stick_sensor("DevSrvsID:41", raw.data(), 17, &latch, out));
    return out[1];
  };
  assert(!pulso_stick_sensor("DevSrvsID:43", nullptr, 0, nullptr, nullptr));
  assert(!pulso_stick_sensor("DevSrvsID:41", raw.data(), 16, &latch, out));
  assert(run() == 0);
  raw[14] = 1;
  assert(run() > 1.57 && run() < 1.58);
  raw[14] = 0;
  assert(run() > 1.57);
  assert(pulso_stick_sensor("DevSrvsID:42", raw.data(), 17, &other, out));
  assert(out[1] < -0.78 && out[1] > -0.79 && other.latch == 0);
  raw[14] = 1;
  assert(run() == 0);
  raw[6] = 128;
  assert(pulso_stick_sensor("DevSrvsID:42", raw.data(), 17, &other, out) && out[1] == 0);
}
