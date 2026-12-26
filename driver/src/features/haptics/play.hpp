#pragma once
#include "domain/haptics.hpp"

namespace haptics {
// One session owns one device. Cancellation takes precedence over subsequent pulses.
template <class Adapter, class Wait> bool play(Adapter &adapter, const Effect &effect, Wait wait) {
  if (!effect.valid(adapter.capabilities()))
    return false;
  for (unsigned i = 0; i < effect.repeats; ++i) {
    if (!wait(i ? 100 : 0))
      return true;
    const bool started = adapter.start(effect);
    const bool elapsed = started && wait(effect.milliseconds);
    if (!adapter.stop()) {
      adapter.stop();
      return false;
    }
    if (!started || !elapsed)
      return started;
  }
  return true;
}
} // namespace haptics
