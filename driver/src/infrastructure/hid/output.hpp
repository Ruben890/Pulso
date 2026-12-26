#pragma once
#include <chrono>
#include <cstdint>
#include <mutex>
#include <optional>
#include <span>

namespace hid {
struct Vibration {
  uint8_t left, right, duration;
};

class OutputRouter {
  using Clock = std::chrono::steady_clock;
  std::mutex lock;
  std::optional<Vibration> pending;
  Clock::time_point next{};
  bool connected = true, running = false;

public:
  bool submit(uint32_t id, std::span<const uint8_t> data, Clock::time_point now = Clock::now()) {
    if (id != 2 || data.size() != 4 || data[0] != id || data[1] > 100 || data[2] > 100 || data[3] > 50 ||
        (!data[3] && (data[1] || data[2])))
      return false;
    std::lock_guard guard(lock);
    const bool stop = !data[1] && !data[2];
    if (!connected || (now < next && !(running && stop)))
      return false;
    running = !stop;
    next = now + std::chrono::milliseconds(20);
    pending = Vibration{data[1], data[2], data[3]};
    return true;
  }

  std::optional<Vibration> take() {
    std::lock_guard guard(lock);
    auto value = pending;
    pending.reset();
    return value;
  }

  void close() {
    std::lock_guard guard(lock);
    connected = false;
    pending.reset();
  }
};
} // namespace hid
