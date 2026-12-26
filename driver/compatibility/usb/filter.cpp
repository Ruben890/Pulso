#include "domain/protocol/adapter.hpp"
#include "udc.h"
#include <algorithm>

extern "C" void udc_correct(const udc_input_filter *filter, unsigned char *data, int length) {
  if (!filter || (!filter->gain && !filter->custom) || !data || length < 18)
    return;
  auto raw = gip().parse({data, static_cast<size_t>(length)});
  if (!raw)
    return;
  ControllerConfiguration config;
  config.calibration.stickRadii = {filter->left_radius, filter->right_radius};
  config.calibration.leftYToRightXPermille = filter->gain;
  if (filter->custom) {
    std::copy_n(filter->travel, 8, config.calibration.travel.begin());
    std::copy_n(filter->trigger_curve, config.calibration.triggerCurve.size(),
                config.calibration.triggerCurve.begin());
    unsigned bits = 0;
    for (unsigned i = 0; i < 10; i++) {
      if (filter->mapping[i] >= 10)
        return;
      if (raw->buttons & (1u << i))
        bits |= 1u << filter->mapping[i];
    }
    data[4] = (data[4] & 3) | ((bits & 15) << 4) | ((bits >> 6) & 12);
    data[5] = (data[5] & 15) | (bits & 240);
  }
  const auto result = calibrated(*raw, config);
  for (size_t j = 0; j < 2; ++j) {
    if (result.triggers[j] == raw->triggers[j])
      continue;
    data[6 + 2 * j] = result.triggers[j] & 255;
    data[7 + 2 * j] = result.triggers[j] >> 8;
  }
  for (size_t j = 0; j < result.axes.size(); ++j) {
    auto value = static_cast<uint16_t>(result.axes[j]);
    data[10 + 2 * j] = value & 255;
    data[11 + 2 * j] = value >> 8;
  }
}
