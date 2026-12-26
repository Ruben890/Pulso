#pragma once
#include "domain/motion.hpp"
#include "switch.hpp"
#include <algorithm>

namespace nintendo {
struct Calibration {
  std::array<int, 3> zero{}, gravity{16384, 16384, 16384}, angular{13371, 13371, 13371};

  static std::optional<Calibration> factory(std::span<const uint8_t> packet) {
    constexpr std::array<uint8_t, 7> header{0x90, 0x10, 0x20, 0x60, 0, 0, 24};
    if (packet.size() != 49 || packet[0] != 0x21 ||
        !std::equal(header.begin(), header.end(), packet.begin() + 13))
      return {};
    Calibration result;
    for (size_t i = 0; i < 3; ++i) {
      auto read = [&](size_t offset) { return int(int16_t(word(packet, 20 + offset + 2 * i))); };
      result.zero[i] = read(12);
      result.angular[i] = read(18) - result.zero[i];
      result.gravity[i] = read(6) - read(0);
      if (std::abs(result.zero[i]) > 4096 || std::abs(read(0)) > 4096 || result.angular[i] < 8000 ||
          result.angular[i] > 20000 || result.gravity[i] < 10000 || result.gravity[i] > 24000)
        return {};
    }
    return result;
  }

  motion::Reading convert(Model side, const Sample &sample) const {
    motion::Reading value;
    constexpr std::array<size_t, 3> axes{1, 2, 0};
    const int direction = side == Model::Right ? -1 : 1;
    const std::array signs{-direction, direction, -1};
    for (size_t axis = 0; axis < 3; ++axis) {
      size_t i = axes[axis];
      value.milliDegrees[axis] =
          std::clamp(int(std::lround(signs[axis] * 936000.0 * (sample.rotation[i] - zero[i]) / angular[i])),
                     -2300000, 2300000);
      value.milliGravity[axis] = std::clamp(
          int(std::lround(signs[axis] * 4000.0 * sample.acceleration[i] / gravity[i])), -8000, 8000);
    }
    return value;
  }
};

struct Frame {
  motion::Reading reading;
  int64_t micros;
};

using Batch = std::array<Frame, 3>;

class Imu {
  int64_t last{};

public:
  Calibration calibration{};

  Batch process(Model side, const Reading &report, int64_t arrival) {
    Batch result{};
    // Full mode stores newest first. Anchor the burst to host monotonic time.
    const auto end = std::max<int64_t>(arrival, last ? last + 3 : 15000);
    const auto step = std::min<int64_t>(5000, (end - last) / 3);
    for (size_t i = 0; i < 3; ++i) {
      auto value = calibration.convert(side, report.motion[2 - i]);
      if (report.battery)
        value.battery = int(*report.battery);
      result[i] = {value, end - (2 - int64_t(i)) * step};
    }
    last = end;
    return result;
  }
};

enum class Source { Left, Right, Rigid };

class CombinedImu {
  std::optional<Batch> left, right;

public:
  std::optional<Batch> submit(Model side, Source source, const Batch &batch) {
    if (side != Model::Left && side != Model::Right)
      return {};
    if (source != Source::Rigid) {
      if ((side == Model::Left) == (source == Source::Left))
        return batch;
      return {};
    }
    (side == Model::Left ? left : right) = batch;
    if (!left || !right || std::abs(left->back().micros - right->back().micros) > 5000)
      return {};
    auto result = *left;
    for (size_t i = 0; i < 3; ++i) {
      auto &a = result[i].reading;
      const auto &b = (*right)[i].reading;
      result[i].micros = std::max(result[i].micros, (*right)[i].micros);
      a.battery = -1;
      for (size_t j = 0; j < 3; ++j) {
        a.milliDegrees[j] = (a.milliDegrees[j] + b.milliDegrees[j]) / 2;
        a.milliGravity[j] = (a.milliGravity[j] + b.milliGravity[j]) / 2;
      }
    }
    left.reset();
    right.reset();
    return result;
  }
};
} // namespace nintendo
