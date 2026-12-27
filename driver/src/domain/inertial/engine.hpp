#pragma once
#include "gesture.hpp"
#include "tilt.hpp"

namespace inertial {
enum class Source : uint8_t { Stick, Physical, Hybrid, Automatic };
enum class Plane : uint8_t { PitchYaw, PitchRoll, YawRoll };

enum class Rotation : uint8_t { Flat, Right, Left };

struct Profile {
  Source source{};
  Plane plane{};
  Vector gain{180, 180, 180};
  double deadzone = 0.12, smoothing = 0.03;
  bool quadratic{};
  uint64_t gate{}, modifier{}, trigger{};
  GestureProfile gesture{};
  bool absolute{}, vertical{}, invertX{}, invertY{}, edgeBoost{};
  Rotation rotation{};
  double tiltLimit = 45;
  TiltAxis horizontalAxis{}, verticalAxis{};
};

struct Input {
  double x{}, y{};
  uint64_t buttons{};
  Sample physical{};
  bool valid{};
};

class Engine {
  Orientation pose{};
  Vector velocity{};
  GesturePlayer player{};
  bool pressed{}, initialized{}, returningFromTurn{};

  static double safe(double number, double limit) {
    return std::isfinite(number) ? std::clamp(number, -limit, limit) : 0;
  }

public:
  void gesture(GestureProfile effect) {
    if (effect.kind == Gesture::Center)
      center();
    else
      player.start(effect);
  }

  void center() { *this = {}; }

  Sample step(const Profile &profile, const Input &input, double dt) {
    if (!(dt > 0 && dt <= 0.1)) {
      center();
      return {};
    }
    if (profile.source == Source::Automatic && input.valid) {
      center();
      auto measured = input.physical;
      for (auto &axis : measured.gyro)
        axis = safe(axis, 2000);
      for (auto &axis : measured.acceleration)
        axis = safe(axis, 8);
      return measured;
    }
    Sample output{};
    const bool physical = profile.source != Source::Stick && input.valid;
    if (physical && profile.source == Source::Physical)
      output = input.physical;
    const bool on = profile.trigger && (input.buttons & profile.trigger) == profile.trigger;
    if (on && !pressed) {
      gesture(profile.gesture);
    }
    pressed = on;
    if (profile.source != Source::Physical) {
      if (!initialized) {
        pose = neutralPose(profile.vertical);
        initialized = true;
      }
      const double x = safe(input.x, 1), y = safe(input.y, 1), distance = std::hypot(x, y);
      const double dead = std::abs(safe(profile.deadzone, 0.95));
      Vector desired{};
      if (distance > dead && (input.buttons & profile.gate) == profile.gate) {
        double scale = (std::min(distance, 1.) - dead) / (1 - dead);
        if (profile.quadratic)
          scale *= scale;
        size_t vertical = 0, horizontal = 1;
        if (!profile.absolute) {
          vertical = profile.plane == Plane::YawRoll ? 1 : 0;
          horizontal = profile.plane == Plane::PitchYaw ? 1 : 2;
          if (profile.modifier && (input.buttons & profile.modifier) == profile.modifier)
            horizontal = 3 - vertical - horizontal;
        }
        desired[horizontal] = x * scale / distance;
        desired[vertical] = y * scale / distance;
      }
      const double tau = std::abs(safe(profile.smoothing, 1));
      const double alpha = tau > 0 ? 1 - std::exp(-dt / tau) : 1;
      if (profile.absolute) {
        const double x = profile.invertX ? -desired[1] : desired[1];
        const double y = profile.invertY ? -desired[0] : desired[0];
        Vector horizontal{}, vertical{-y, 0, 0};
        horizontal[profile.vertical ? 1 : 2] = -x;
        if (!profile.vertical && profile.rotation != Rotation::Flat) {
          const double sign = profile.rotation == Rotation::Right ? 1. : -1.;
          horizontal = {-sign * x, 0, 0};
          vertical = {0, 0, sign * y};
        }
        auto offset = axisOffset(profile.horizontalAxis, x, horizontal);
        const auto upDown = axisOffset(profile.verticalAxis, y, vertical);
        for (size_t i = 0; i < offset.size(); ++i)
          offset[i] += upDown[i];
        // Preserve the original curve until the last quarter of radial travel.
        const double edge = std::clamp((distance - 0.75) * 4, 0., 1.);
        const double extra = profile.edgeBoost ? 25 * edge * edge : 0;
        // Let a turn finish before absolute positioning starts to recenter the pose.
        if (player.turning()) {
          returningFromTurn = true;
        } else {
          output.gyro = tiltRate(pose, profile.vertical, offset, profile.tiltLimit + extra, alpha, dt);
          if (returningFromTurn) {
            constexpr double returnRate = 90;
            returningFromTurn = std::abs(output.gyro[1]) > returnRate;
            output.gyro[1] = safe(output.gyro[1], returnRate);
          }
        }
      } else {
        for (size_t axis = 0; axis < 3; ++axis) {
          velocity[axis] += (desired[axis] * safe(profile.gain[axis], 1080) - velocity[axis]) * alpha;
          output.gyro[axis] += velocity[axis];
        }
      }
      player.apply(output, dt);
    }
    for (auto &axis : output.gyro)
      axis = safe(axis, 2000);
    if (profile.source != Source::Physical) {
      pose.advance(output.gyro, dt);
      const auto gravity = physical ? pose.local(input.physical.acceleration) : pose.gravity();
      const auto rate = physical ? pose.local(input.physical.gyro) : Vector{};
      for (size_t i = 0; i < 3; ++i) {
        output.acceleration[i] += gravity[i] - (i == 1 ? 1 : 0);
        output.gyro[i] = safe(output.gyro[i] + rate[i], 2000);
      }
    }
    for (auto &axis : output.acceleration)
      axis = safe(axis, 8);
    return output;
  }
};
} // namespace inertial
