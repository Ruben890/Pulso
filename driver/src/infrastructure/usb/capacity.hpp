#pragma once
#include <array>
#include <cstdint>
#include <mutex>
#include <stdexcept>

class TransferCapacity {
  struct Entry {
    uint64_t device;
    bool active;
    bool stalled;
  };

  inline static std::mutex mutex;
  inline static std::array<Entry, 128> slots{};
  Entry *entry{};

public:
  explicit TransferCapacity(uint64_t device) {
    std::lock_guard guard(mutex);
    unsigned count = 0;
    for (auto &slot : slots) {
      if (!slot.active) {
        entry = &slot;
        continue;
      }
      if (device && slot.device == device) {
        if (slot.stalled)
          throw std::runtime_error("USB device awaiting cancelled transfer");
        ++count;
      }
    }
    if (count >= 4)
      throw std::runtime_error("USB device transfer capacity exhausted");
    if (!entry)
      throw std::runtime_error("Global USB transfer capacity exhausted");
    *entry = {device, true, false};
  }

  TransferCapacity(const TransferCapacity &) = delete;

  TransferCapacity &operator=(const TransferCapacity &) = delete;

  void retire() noexcept {
    std::lock_guard guard(mutex);
    entry->stalled = true;
  }

  bool available() const noexcept {
    std::lock_guard guard(mutex);
    for (const auto &slot : slots)
      if (entry->device && slot.device == entry->device && slot.stalled)
        return false;
    return true;
  }

  ~TransferCapacity() {
    std::lock_guard guard(mutex);
    *entry = {};
  }
};
