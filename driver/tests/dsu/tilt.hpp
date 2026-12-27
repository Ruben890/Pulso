#pragma once
#include "domain/inertial/engine.hpp"
#include "infrastructure/dsu/bridge.h"
#include <cassert>

inline void tiltTests() {
  using namespace inertial;
  for (double hz : {30., 60., 100., 200.}) {
    for (bool vertical : {false, true}) {
      Engine engine;
      Profile profile;
      profile.absolute = true;
      profile.vertical = vertical;
      Input input;
      auto settle = [&] {
        Sample sample;
        for (int i = 0; i < hz * 2; ++i)
          sample = engine.step(profile, input, 1 / hz);
        assert(sample.gyro == Vector{});
        return sample.acceleration;
      };
      const auto rest = settle();
      assert(std::abs(rest[vertical ? 2 : 1] - (vertical ? -1 : 1)) < 1e-8);
      input.x = 1;
      const auto lateralAxis = vertical ? 1 : 2;
      assert(engine.step(profile, input, 1 / hz).gyro[lateralAxis] < 0);
      auto right = settle();
      assert(std::abs(right[0] + std::sqrt(0.5)) < 1e-8);
      input.x = -1;
      assert(engine.step(profile, input, 1 / hz).gyro[lateralAxis] > 0);
      assert(std::abs(settle()[0] + right[0]) < 1e-8);
      input.y = 1;
      const auto diagonal = settle();
      assert(std::abs(std::abs(diagonal[vertical ? 2 : 1]) - std::sqrt(0.5)) < 1e-8);
      input.x = 0;
      profile.tiltLimit = 30;
      assert(std::abs(settle()[vertical ? 1 : 2] - 0.5) < 1e-8);
      input.y = -1;
      assert(engine.step(profile, input, 1 / hz).gyro[0] > 0);
      assert(std::abs(settle()[vertical ? 1 : 2] + 0.5) < 1e-8);
      input.y = 1;
      assert(engine.step(profile, input, 1 / hz).gyro[0] < 0);
      assert(std::abs(settle()[vertical ? 1 : 2] - 0.5) < 1e-8);
      input.y = 0.05;
      const auto released = settle();
      for (size_t i = 0; i < 3; ++i)
        assert(std::abs(rest[i] - released[i]) < 1e-8);
      profile.gate = 1;
      input.y = 1;
      assert(std::abs(settle()[vertical ? 1 : 2]) < 1e-8);
      profile.source = Source::Automatic;
      input.valid = true;
      input.physical.acceleration = {1, 0, 0};
      assert(settle() == input.physical.acceleration);
    }
  }
  auto *preview = pulso_preview_create();
  assert(preview);
  PulsoProfile settings{};
  settings.absoluteTilt = settings.verticalStart = 1;
  settings.tiltLimit = 30;
  PulsoInput input{};
  input.lx = -32768;
  for (int i = 0; i < 10; ++i)
    pulso_preview_step(preview, settings, input, 0.01);
  assert(std::abs(pulso_preview_step(preview, settings, input, 0.01).ax - 0.5) < 1e-8);
  pulso_preview_center(preview);
  assert(std::abs(pulso_preview_step(preview, settings, {}, 0.01).az + 1) < 1e-8);
  settings.verticalStart = 0;
  auto checkAxes = [&](double sign) {
    pulso_preview_center(preview);
    for (int direction : {-1, 1}) {
      input.lx = int16_t(direction * 16384);
      input.ly = 0;
      for (int i = 0; i < 40; ++i)
        pulso_preview_step(preview, settings, input, 0.01);
      const double expected = sign * direction * std::sin(std::numbers::pi / 12);
      assert(std::abs(pulso_preview_step(preview, settings, input, 0.01).az - expected) < 1e-8);
      input.ly = input.lx;
      input.lx = 0;
      for (int i = 0; i < 40; ++i)
        pulso_preview_step(preview, settings, input, 0.01);
      assert(std::abs(pulso_preview_step(preview, settings, input, 0.01).ax - expected) < 1e-8);
    }
  };
  settings.horizontalRight = 1;
  settings.edgeBoost = 1;
  checkAxes(1);
  settings.invertX = settings.invertY = 1;
  checkAxes(-1);
  settings.invertX = settings.invertY = settings.horizontalRight = 0;
  settings.horizontalLeft = 1;
  checkAxes(-1);
  settings.tiltLimit = 20;
  input.ly = -32768;
  for (int i = 0; i < 40; ++i)
    pulso_preview_step(preview, settings, input, 0.01);
  assert(std::abs(pulso_preview_step(preview, settings, input, 0.01).ax - std::sqrt(0.5)) < 1e-8);
  pulso_preview_free(preview);
}
