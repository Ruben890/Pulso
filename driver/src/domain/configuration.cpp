#include "model.hpp"
#include <algorithm>
#include <cmath>
#include <cstdlib>

namespace {
void compensate(ControllerState &state, const ControllerCalibration &c) {
  if (!c.leftYToRightXPermille)
    return;
  const int64_t x = state.axes[0], y = state.axes[1], radius = c.stickRadii[0];
  if (x * x + y * y <= radius * radius)
    return;
  // Coupling varies with the physical position of the right stick. Never add
  // motion, reverse its direction or reduce the available full-scale travel.
  const int rx = state.axes[2];
  const auto estimate = y * c.leftYToRightXPermille;
  if (rx * estimate <= 0)
    return;
  constexpr int halfScale = 16384;
  const int magnitude = std::abs(rx);
  const int fullScale = rx < 0 ? 32768 : 32767;
  const double weight = std::min(1.0, double(fullScale - magnitude) / (fullScale - halfScale));
  const auto reduction = std::min<long>(magnitude, std::lround(std::abs(estimate) * weight / 1000.0));
  state.axes[2] = static_cast<int16_t>(rx > 0 ? rx - reduction : rx + reduction);
}
} // namespace

ControllerState calibrated(ControllerState state, const ControllerConfiguration &config) {
  compensate(state, config.calibration);
  for (auto &axis : state.axes)
    if (std::abs(int(axis)) <= config.calibration.deadzone)
      axis = 0;
  // Keep the two sticks independent, including at diagonal and full-scale positions.
  for (size_t stick = 0; stick < config.calibration.stickRadii.size(); stick++) {
    int64_t radius = config.calibration.stickRadii[stick];
    if (!radius)
      continue;
    auto &x = state.axes[stick * 2];
    auto &y = state.axes[stick * 2 + 1];
    const auto squared = int64_t(x) * x + int64_t(y) * y;
    if (squared <= radius * radius) {
      x = 0;
      y = 0;
      continue;
    }
    // Blend into the original response before the shortest calibrated endpoint.
    const double end = std::min(3.0 * radius, 32768.0 * 0.65);
    if (end > radius && squared < end * end) {
      const double magnitude = std::sqrt(double(squared));
      const double scale = (1.0 - radius / magnitude) * end / (end - radius);
      x = static_cast<int16_t>(std::lround(x * scale));
      y = static_cast<int16_t>(std::lround(y * scale));
    }
  }
  for (size_t j = 0; j < state.axes.size(); ++j) {
    auto &axis = state.axes[j];
    int limit = config.calibration.travel[j * 2 + (axis > 0)];
    if (limit >= 65 && limit < 100)
      axis = static_cast<int16_t>(std::clamp(int(axis) * 100 / limit, -32768, 32767));
  }
  const auto &curve = config.calibration.triggerCurve;
  // Optional LT-to-RT coupling margin. Return to the original curve at twice the margin.
  const int margin = state.triggers[0] * curve[6] / 100;
  if (margin && state.triggers[1] < 2 * margin)
    state.triggers[1] = 2 * std::max(0, int(state.triggers[1]) - margin);
  for (size_t i = 0; i < state.triggers.size(); ++i) {
    const int start = curve[3 * i], end = curve[3 * i + 1], response = curve[3 * i + 2];
    if (end <= start || (start == 0 && end == 100 && response == 100))
      continue;
    const double t = std::clamp((state.triggers[i] * 100.0 / 1023 - start) / (end - start), 0.0, 1.0);
    state.triggers[i] =
        static_cast<uint16_t>(std::lround(1023 * (t + (response - 100) / 100.0 * t * (1 - t))));
  }
  if (!config.buttonMap.empty()) {
    const auto count = config.buttonMap.size();
    if (count > 16 && count != 64)
      return state;
    uint64_t mapped = count == 64 ? 0 : state.buttons & (~uint64_t{0} << count);
    for (size_t i = 0; i < count; ++i) {
      const auto target = config.buttonMap[i];
      if (target >= count)
        return state;
      if (state.buttons & (uint64_t{1} << i))
        mapped |= uint64_t{1} << target;
    }
    state.buttons = mapped;
  }
  return state;
}
