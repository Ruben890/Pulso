#pragma once
#include "domain/inertial/engine.hpp"
#include <cassert>

inline void axisRouteTests() {
  using namespace inertial;
  Profile original;
  original.absolute = true;
  original.rotation = Rotation::Right;
  original.smoothing = 0.06;
  original.trigger = 1u << 5;
  original.gesture.kind = Gesture::Turn;
  auto routed = original;
  routed.verticalAxis = TiltAxis::PitchRoll;
  for (double direction : {-1., 1.}) {
    Engine before, after;
    Input input;
    input.x = direction;
    for (int frame = 0; frame < 100; ++frame) {
      auto a = before.step(original, input, 0.01);
      auto b = after.step(routed, input, 0.01);
      assert(a.acceleration == b.acceleration && a.gyro == b.gyro);
    }
    after.center();
    input.x = 0;
    input.y = direction;
    auto sample = after.step(routed, input, 0.01);
    assert(sample.gyro[0] * direction < 0 && sample.gyro[2] * direction > 0);
  }
  Engine engine;
  Input input;
  input.buttons = original.trigger;
  double turn = 0;
  for (int frame = 0; frame < 45; ++frame)
    turn += engine.step(routed, input, 0.01).gyro[1] * 0.01;
  assert(std::abs(turn - 45.) < 0.01);
  for (int frame = 0; frame < 200; ++frame)
    assert(std::abs(engine.step(routed, input, 0.01).gyro[1]) <= 90.);
  assert(engine.step(routed, input, 0.01).gyro == Vector{});
}
