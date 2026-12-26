#pragma once
#include "domain/inertial/engine.hpp"
#include "infrastructure/dsu/bridge.h"
#include <cassert>

inline void previewTests() {
  auto *preview = pulso_preview_create();
  assert(preview);
  PulsoProfile profile{};
  profile.right = 1;
  profile.pitch = 90;
  profile.yaw = 180;
  PulsoInput input{};
  input.ly = -32768;
  assert(pulso_preview_step(preview, profile, input, 0.05).gx == 0);
  input.ry = -32768;
  PulsoInput result{};
  for (int i = 0; i < 20; ++i)
    result = pulso_preview_step(preview, profile, input, 0.05);
  assert(result.gx == -90 && std::abs(result.ay) < 1e-9 && result.az > 0.9999);
  pulso_preview_center(preview);
  input.ry = 0;
  input.rx = -32768;
  result = pulso_preview_step(preview, profile, input, 0.05);
  assert(result.gy == -180 && result.ay == 1);
  pulso_preview_free(preview);

  inertial::Engine engine;
  inertial::Profile automatic;
  automatic.source = inertial::Source::Automatic;
  automatic.smoothing = 0;
  inertial::Input sample{};
  sample.x = 1;
  assert(engine.step(automatic, sample, 0.05).gyro[1] == 180);
  sample.valid = true;
  sample.physical.gyro = {30, 0, 0};
  assert(engine.step(automatic, sample, 0.05).gyro == sample.physical.gyro);
  sample.valid = false;
  assert(engine.step(automatic, sample, 0.05).gyro[1] == 180);
}
