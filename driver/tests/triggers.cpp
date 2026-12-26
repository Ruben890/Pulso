#include "domain/model.hpp"
#include <cassert>

void triggerTests() {
  ControllerConfiguration config;
  for (int response : {0, 40, 100, 170, 200}) {
    config.calibration.triggerCurve = {4, 80, static_cast<uint8_t>(response), 0, 100, 100};
    int previous = 0;
    for (int i = 0; i <= 1023; i++) {
      ControllerState raw;
      raw.triggers.fill(i);
      auto output = calibrated(raw, config);
      assert(output.triggers[1] == i);
      assert(output.triggers[0] >= previous && output.triggers[0] <= 1023);
      if (i <= 40)
        assert(output.triggers[0] == 0);
      if (i >= 819)
        assert(output.triggers[0] == 1023);
      previous = output.triggers[0];
    }
  }
}
