#include "domain/inertial/engine.hpp"
#include <cassert>
#include <limits>

static_assert(inertial::Gesture::None == inertial::Gesture{0});
static_assert(inertial::Gesture::Shake == inertial::Gesture{1});
static_assert(inertial::Gesture::Forward == inertial::Gesture{2});
static_assert(inertial::Gesture::Back == inertial::Gesture{3});
static_assert(inertial::Gesture::Left == inertial::Gesture{4});
static_assert(inertial::Gesture::Right == inertial::Gesture{5});
static_assert(inertial::Gesture::Turn == inertial::Gesture{6});
static_assert(inertial::Gesture::Pitch == inertial::Gesture{7});
static_assert(inertial::Gesture::Roll == inertial::Gesture{8});
static_assert(inertial::Gesture::Up == inertial::Gesture{9});
static_assert(inertial::Gesture::Down == inertial::Gesture{10});
static_assert(inertial::Gesture::Circle == inertial::Gesture{11});
static_assert(inertial::Gesture::Oscillate == inertial::Gesture{12});
static_assert(inertial::Gesture::Throw == inertial::Gesture{13});
static_assert(inertial::Gesture::Alternate == inertial::Gesture{14});
static_assert(inertial::Gesture::Center == inertial::Gesture{15});
static_assert(inertial::Source::Stick == inertial::Source{0});
static_assert(inertial::Source::Physical == inertial::Source{1});
static_assert(inertial::Source::Hybrid == inertial::Source{2});
static_assert(inertial::Source::Automatic == inertial::Source{3});
static_assert(inertial::Plane::PitchYaw == inertial::Plane{0});
static_assert(inertial::Plane::PitchRoll == inertial::Plane{1});
static_assert(inertial::Plane::YawRoll == inertial::Plane{2});
static_assert(inertial::TiltAxis::Automatic == inertial::TiltAxis{0});
static_assert(inertial::TiltAxis::Pitch == inertial::TiltAxis{1});
static_assert(inertial::TiltAxis::Yaw == inertial::TiltAxis{2});
static_assert(inertial::TiltAxis::Roll == inertial::TiltAxis{3});
static_assert(inertial::TiltAxis::PitchRoll == inertial::TiltAxis{4});
static_assert(inertial::Rotation::Flat == inertial::Rotation{0});
static_assert(inertial::Rotation::Right == inertial::Rotation{1});
static_assert(inertial::Rotation::Left == inertial::Rotation{2});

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
