#pragma once
#include "calibration.hpp"
#include <atomic>
#include <condition_variable>
#include <mutex>
#include <thread>

class PreferenceReload {
  std::mutex mutex;
  std::condition_variable_any timer;
  ControllerConfiguration pending;
  std::atomic<bool> ready{};
  std::jthread worker;

public:
  void start(ControllerIdentity id, ControllerConfiguration initial,
             PreferenceRoute route = PreferenceRoute::Driver) {
    worker = std::jthread(
        [this, route, id = std::move(id), current = std::move(initial)](std::stop_token stop) mutable {
          std::unique_lock lock(mutex);
          while (!stop.stop_requested()) {
            timer.wait_for(lock, stop, std::chrono::seconds(1), [] { return false; });
            if (stop.stop_requested())
              return;
            lock.unlock();
            try {
              auto next = current;
              if (loadPreferences(id, next, route) && next != current) {
                current = next;
                std::lock_guard guard(mutex);
                pending = std::move(next);
                ready.store(true, std::memory_order_release);
              }
            } catch (const std::exception &) {
              // Keep the last valid snapshot and retry on the next interval.
            }
            lock.lock();
          }
        });
  }

  bool apply(ControllerConfiguration &target) {
    if (!ready.load(std::memory_order_acquire))
      return false;
    std::unique_lock lock(mutex, std::try_to_lock);
    if (!lock)
      return false;
    std::swap(target, pending);
    ready.store(false, std::memory_order_release);
    return true;
  }
};
