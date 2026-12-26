#include "domain/inertial/engine.hpp"
#include <cassert>
#include <limits>

void inertialTests() {
  using namespace inertial;
  Engine engine;
  Profile profile;
  profile.smoothing = 0;
  Input input;
  auto rest = engine.step(profile, input, 0.01);
  assert((rest.acceleration == Vector{0, 1, 0}));
  input.y = 1;
  Sample value;
  for (int n = 0; n < 50; ++n)
    value = engine.step(profile, input, 0.01);
  assert(value.gyro[0] == 180 && std::abs(value.acceleration[2] + 1) < 1e-9);
  input.y = 0;
  assert(std::abs(engine.step(profile, input, 0.01).acceleration[2] + 1) < 1e-9);
  engine.center();
  profile.gate = 3;
  profile.modifier = 4;
  input.x = 1;
  input.buttons = 1;
  assert(engine.step(profile, input, 0.01).gyro == Vector{});
  input.buttons = 3;
  assert(engine.step(profile, input, 0.01).gyro[1] == 180);
  input.buttons = 7;
  assert(engine.step(profile, input, 0.01).gyro[2] == 180);
  input.x = std::numeric_limits<double>::quiet_NaN();
  assert(engine.step(profile, input, 0.01).gyro == Vector{});
  assert(engine.step(profile, input, 2).acceleration == rest.acceleration);
  profile.source = Source::Hybrid;
  input.valid = true;
  input.physical.acceleration = {1, 0, 0};
  assert(engine.step(profile, input, 0.01).acceleration == input.physical.acceleration);
  profile.source = Source::Physical;
  input.physical.gyro[0] = std::numeric_limits<double>::infinity();
  assert(engine.step(profile, input, 0.01).gyro[0] == 0);
  profile = {};
  input = {};
  for (int kind = 1; kind < int(Gesture::Center); ++kind) {
    engine.center();
    engine.gesture({Gesture(kind)});
    bool moved = false;
    for (int i = 0; i < 200; ++i) {
      auto frame = engine.step(profile, input, 0.005);
      moved |= frame.gyro != Vector{} || frame.acceleration != rest.acceleration;
      if (i > 100) {
        auto [x, y, z] = frame.acceleration;
        assert(std::abs(std::hypot(x, y, z) - 1) < 1e-9 && frame.gyro == Vector{});
      }
    }
    assert(moved);
  }
  Orientation pose;
  for (int i = 0; i < 200000; ++i)
    pose.advance({123, 46, -56}, 0.005);
  auto [x, y, z] = pose.gravity();
  assert(std::abs(std::hypot(x, y, z) - 1) < 1e-9);
}
