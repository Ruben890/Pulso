#include "features/profiles/profiles.hpp"
#include <cassert>

void compensationTests() {
  Profiles profiles;
  auto config = profiles.settings.at({8406, 8204});
  ControllerState raw;
  raw.axes = {-32768, -22014, -9036, 1599};
  auto baseline = calibrated(raw, config);
  auto isolated = raw;
  isolated.axes[0] = isolated.axes[1] = 0;
  auto independent = calibrated(isolated, config);
  assert(baseline.axes[2] == independent.axes[2] && baseline.axes[3] == independent.axes[3]);
  assert(baseline.axes[2] < 0 && baseline.axes[3] > 0);
  config.calibration.leftYToRightXPermille = 395;
  auto clean = calibrated(raw, config);
  assert(clean.axes[0] == -32768 && clean.axes[1] == -22014 && clean.axes[2] == 0 && clean.axes[3] == 0);
  raw.axes = {-58, -983, 21983, -28971};
  auto right = calibrated(raw, config);
  assert(right.axes[2] == 21983 && right.axes[3] == -28971);
  raw.axes = {0, 20000, 15900, -3000};
  auto both = calibrated(raw, config);
  assert(both.axes[2] == 5097 && both.axes[3] == -1911);
  raw.axes = {0, -32768, 32767, 0};
  assert(calibrated(raw, config).axes[2] == 32767);
  raw.axes = {0, 32767, -32768, 0};
  assert(calibrated(raw, config).axes[2] == -32768);

  raw.axes = {1025, 32767, 1128, 584};
  assert(calibrated(raw, config).axes[2] == 0);
  raw.axes = {0, 32767, -15000, 0};
  assert(calibrated(raw, config).axes[2] == -15000);
  raw.axes = {0, 32767, 32767, 0};
  assert(calibrated(raw, config).axes[2] == 32767);
  for (int y : {-32768, -12000, 0, 23000, 32767}) {
    int previous = -32768;
    for (int r = -32768; r < 32768; ++r) {
      raw.axes = {0, int16_t(y), int16_t(r), 0};
      int result = calibrated(raw, config).axes[2];
      assert(result >= previous && result * r >= 0 && std::abs(result) <= std::abs(r));
      previous = result;
    }
  }
}
