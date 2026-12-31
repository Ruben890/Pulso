#pragma once
#include "enum/output_kind.hpp"
#include <algorithm>
#include <array>
#include <atomic>
#include <chrono>
#include <condition_variable>
#include <cstdint>
#include <functional>
#include <mutex>
#include <optional>
#include <span>
#include <thread>
#include <utility>

namespace usb {
class Output {
public:
  using Kind = OutputKind;
  using Writer = std::function<int(std::span<uint8_t>)>;

private:
  using Clock = std::chrono::steady_clock;

  struct Packet {
    std::array<uint8_t, 64> bytes{};
    size_t length{};
    Clock::time_point deadline{};
  };

  Writer write;
  std::array<Packet, 16> fifo{};
  size_t head{}, count{};
  std::optional<Packet> stop, effect;
  std::mutex mutex;
  std::condition_variable ready;
  bool closing{};
  std::atomic<bool> failed{};
  std::jthread worker;

  void run() noexcept {
    Clock::time_point nextEffect{};
    for (;;) {
      Packet packet;
      {
        std::unique_lock lock(mutex);
        ready.wait(lock, [&] { return closing || stop || count || effect; });
        if (closing)
          return;
        if (stop) {
          packet = *stop;
          stop.reset();
        } else if (count) {
          packet = fifo[head];
          head = (head + 1) % fifo.size();
          --count;
        } else {
          if (Clock::now() < nextEffect) {
            ready.wait_until(lock, nextEffect, [&] { return closing || count || stop; });
            continue;
          }
          packet = *effect;
          effect.reset();
          if (Clock::now() > packet.deadline)
            continue;
          nextEffect = Clock::now() + std::chrono::milliseconds(8);
        }
      }
      try {
        if (!write({packet.bytes.data(), packet.length}))
          continue;
      } catch (...) {
      }
      failed = true;
      return;
    }
  }

public:
  explicit Output(Writer writer) : write(std::move(writer)), worker([this] { run(); }) {}

  ~Output() {
    {
      std::lock_guard lock(mutex);
      closing = true;
    }
    ready.notify_one();
  }

  bool healthy() const noexcept { return !failed.load(); }

  bool push(std::span<const uint8_t> bytes, Kind kind) {
    if (bytes.empty())
      return true;
    Packet packet;
    if (bytes.size() > packet.bytes.size() || failed)
      return false;
    packet.length = bytes.size();
    std::copy(bytes.begin(), bytes.end(), packet.bytes.begin());
    packet.deadline = Clock::now() + std::chrono::milliseconds(100);
    {
      std::lock_guard lock(mutex);
      if (closing || failed)
        return false;
      switch (kind) {
      case Kind::Stop:
        effect.reset();
        stop = packet;
        break;
      case Kind::Effect:
        effect = packet;
        break;
      case Kind::Control:
        if (count == fifo.size())
          return false;
        fifo[(head + count) % fifo.size()] = packet;
        ++count;
        break;
      }
    }
    ready.notify_one();
    return true;
  }
};
} // namespace usb
