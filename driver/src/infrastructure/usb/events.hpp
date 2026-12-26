#pragma once
#include <atomic>
#include <libusb-1.0/libusb.h>
#include <memory>
#include <mutex>
#include <thread>

// The default libusb context outlives all sessions. No worker survives its final input.
class UsbEvents {
  std::atomic<int> failure{};
  std::atomic<unsigned> errors{};
  std::jthread thread;

public:
  using Pump = int (*)(libusb_context *, timeval *);

  explicit UsbEvents(Pump pump = libusb_handle_events_timeout)
      : thread([this, pump](std::stop_token stop) {
          unsigned failures = 0;
          while (!stop.stop_requested()) {
            timeval timeout{0, 50000};
            int result = pump(nullptr, &timeout);
            if (result < 0 && result != LIBUSB_ERROR_INTERRUPTED) {
              ++errors;
              failure.store(result);
              // Keep dispatching callbacks so cancelled transfers can drain.
              std::this_thread::sleep_for(std::chrono::milliseconds(failures < 5 ? 10u << failures++ : 250u));
            } else if (!result) {
              failures = 0;
              failure.store(0);
            }
          }
        }) {}

  unsigned failuresObserved() const noexcept { return errors.load(); }

  int error() const noexcept { return failure.load(); }

  static std::shared_ptr<UsbEvents> acquire() {
    static std::mutex lock;
    static std::weak_ptr<UsbEvents> instance;
    std::lock_guard guard(lock);
    auto events = instance.lock();
    if (!events) {
      events = std::make_shared<UsbEvents>();
      instance = events;
    }
    return events;
  }
};
