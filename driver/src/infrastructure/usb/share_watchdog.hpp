#pragma once
#include <atomic>
#include <chrono>
#include <cstdlib>
#include <sysexits.h>
#include <thread>

namespace usb {
// Only the separately launched, single-device share process may exit on a stalled pump.
class ShareWatchdog {
  std::atomic<unsigned> progress{};
  std::jthread worker;

public:
  explicit ShareWatchdog(bool supervised) {
    if (!supervised)
      return;
    worker = std::jthread([this](std::stop_token stop) {
      unsigned previous = 0, missed = 0;
      while (!stop.stop_requested()) {
        std::this_thread::sleep_for(std::chrono::milliseconds(250));
        const auto current = progress.load(std::memory_order_relaxed);
        if (expired(previous, current, missed) && !stop.stop_requested())
          std::_Exit(EX_TEMPFAIL);
        previous = current;
      }
    });
  }

  static bool expired(unsigned previous, unsigned current, unsigned &missed) noexcept {
    // Count independent checks rather than wall time so a suspended Mac can resume.
    missed = previous == current ? missed + 1 : 0;
    return missed >= 32;
  }

  void tick() noexcept {
    if (worker.joinable())
      progress.fetch_add(1, std::memory_order_relaxed);
  }
};
} // namespace usb
