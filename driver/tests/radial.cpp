#include "domain/model.hpp"
#include <cassert>
#include <cstdlib>

void radialTests() {
  for (int radius : {0, 2294, 4588, 11469}) {
    ControllerConfiguration config;
    config.calibration.stickRadii = {radius, radius};
    for (int axis = 0; axis < 4; ++axis) {
      ControllerState input;
      int previous = -32768;
      for (int i = -32768; i <= 32767; ++i) {
        input.axes[axis] = static_cast<int16_t>(i);
        const auto output = calibrated(input, config);
        const int value = output.axes[axis];
        assert(value >= previous && value - previous <= 3);
        assert(std::abs(value) <= std::abs(i));
        if (std::abs(i) <= radius)
          assert(value == 0);
        if (std::abs(i) >= 32767)
          assert(value == i);
        assert(output.axes[axis ^ 2] == 0);
        previous = value;
      }
    }
  }
}
