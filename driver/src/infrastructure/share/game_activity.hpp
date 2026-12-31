#pragma once
#include "domain/model.hpp"
#include <IOKit/pwr_mgt/IOPMLib.h>
#include <chrono>
#include <cstdlib>

namespace share {
inline const CFStringRef activityName = CFSTR("Pulso - Gamepad activity");

class InputActivity {
  ControllerState baseline{};

public:
  bool changed(const ControllerState &next) {
    // Compare with the last significant sample so gradual movement counts too.
    bool active = baseline.buttons != next.buttons || baseline.hat != next.hat;
    for (size_t i = 0; i < next.axes.size(); ++i)
      active |= std::abs(int(next.axes[i]) - baseline.axes[i]) >= 2048;
    for (size_t i = 0; i < next.triggers.size(); ++i)
      active |= std::abs(int(next.triggers[i]) - baseline.triggers[i]) >= 64;
    if (active)
      baseline = next;
    return active;
  }
};

class GameActivity {
  using Clock = std::chrono::steady_clock;
  Clock::time_point deadline{};
  IOPMAssertionID assertion = kIOPMNullAssertionID;

public:
  GameActivity() = default;
  GameActivity(const GameActivity &) = delete;
  GameActivity &operator=(const GameActivity &) = delete;

  ~GameActivity() { release(); }

  void release() {
    if (assertion != kIOPMNullAssertionID) {
      IOPMAssertionRelease(assertion);
      assertion = kIOPMNullAssertionID;
    }
  }

  void update(bool input, Clock::time_point now) {
    if (!input) {
      if (now >= deadline)
        release();
      return;
    }
    deadline = now + std::chrono::seconds(120);
    if (assertion == kIOPMNullAssertionID) {
      IOPMAssertionID id;
      if (IOPMAssertionCreateWithName(kIOPMAssertionTypePreventUserIdleDisplaySleep, kIOPMAssertionLevelOn,
                                      activityName, &id) == kIOReturnSuccess)
        assertion = id;
    }
  }
};
} // namespace share
