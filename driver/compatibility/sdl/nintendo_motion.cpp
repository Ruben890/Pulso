#include "nintendo_motion.h"
#include <charconv>
#include <cmath>
#include <string_view>

namespace {
template <typename T> bool parse(std::string_view &text, T &number, char delimiter) {
  auto end = text.find(delimiter);
  if (end == text.npos || end == 0)
    return false;
  auto result = std::from_chars(text.data(), text.data() + end, number);
  if (result.ec != std::errc{} || result.ptr != text.data() + end)
    return false;
  text.remove_prefix(end + 1);
  return true;
}
} // namespace

void pulso_imu_open(PulsoImu *imu, const char *path, const char *profiles) {
  *imu = {};
  if (!path || !profiles)
    return;
  std::string_view device(path), rows(profiles);
  constexpr std::string_view prefix = "DevSrvsID:";
  const bool combined = device == "nintendo_joycons_combined";
  uint64_t id{};
  if (!combined) {
    if (!device.starts_with(prefix))
      return;
    device.remove_prefix(prefix.size());
    auto end = device.data() + device.size();
    auto result = std::from_chars(device.data(), end, id);
    if (!id || result.ec != std::errc{} || result.ptr != end)
      return;
  }
  if (rows.size() > 2048)
    return;
  PulsoImu selected{};
  while (!rows.empty()) {
    uint64_t target{};
    unsigned left{};
    PulsoImu row{};
    if (!parse(rows, target, ','))
      return;
    for (auto &gain : row.gain)
      if (!parse(rows, gain, ',') || gain < -300 || gain > 300)
        return;
    if (!parse(rows, row.smoothing, ',') || row.smoothing > 95 || !parse(rows, row.buttons, ',') ||
        !parse(rows, left, ';') || left > 1)
      return;
    if (id != target)
      continue;
    if (selected.active)
      return;
    row.left = combined && left;
    row.active = true;
    selected = row;
  }
  *imu = selected;
}

void pulso_imu_filter(PulsoImu *imu, uint64_t timestamp, uint32_t buttons, const float *input,
                      float *output) {
  bool enabled = (buttons & imu->buttons) == imu->buttons;
  for (int i = 0; i < 3; i++)
    enabled = enabled && std::isfinite(input[i]);
  const auto elapsed = timestamp - imu->timestamp;
  float keep = imu->timestamp && elapsed && elapsed < 100000000
                   ? std::pow(imu->smoothing / 100.f, float(elapsed) / 5000000.f)
                   : 0.f;
  for (int i = 0; i < 3; i++) {
    const float value = enabled ? input[i] * (imu->gain[i] / 100.f) : 0;
    output[i] = enabled ? value + (imu->previous[i] - value) * keep : 0;
    imu->previous[i] = output[i];
  }
  imu->timestamp = enabled ? timestamp : 0;
}
