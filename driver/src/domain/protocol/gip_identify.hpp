#pragma once
#include "adapter.hpp"
#include <algorithm>
#include <chrono>

namespace gipusb {
class Identification {
  using Clock = std::chrono::steady_clock;
  std::array<uint8_t, 4096> storage;
  size_t total{}, used{};
  Clock::time_point expires{};
  bool complete{};

  static std::optional<unsigned> number(std::span<const uint8_t> &bytes) {
    unsigned result{};
    for (unsigned shift = 0; shift <= 7 && !bytes.empty(); shift += 7) {
      auto byte = bytes.front();
      bytes = bytes.subspan(1);
      result |= unsigned(byte & 127) << shift;
      if (!(byte & 128))
        return result;
    }
    return {};
  }

  static bool valid(std::span<const uint8_t> data) {
    if (data.size() < 32)
      return false;
    for (size_t index = 16; index < 32; index += 2) {
      auto offset = word(data, index);
      if (offset && (offset < 32 || offset >= data.size()))
        return false;
    }
    return true;
  }

public:
  struct Progress {
    size_t received, remaining;
  };

  void reset() noexcept {
    total = used = 0;
    complete = false;
  }

  bool received() const noexcept { return complete; }

  std::optional<Progress> accept(std::span<const uint8_t> payload, bool fragmented, bool first,
                                 Clock::time_point now = Clock::now()) {
    auto length = number(payload);
    if (!length)
      return {};
    if (!fragmented) {
      if (first || *length != payload.size() || payload.size() > storage.size() || !valid(payload))
        return {};
      reset();
      complete = true;
      return Progress{payload.size(), 0};
    }
    auto offset = number(payload);
    if (!offset || *length != payload.size())
      return {};
    if (first) {
      if (*offset < 32 || *offset > storage.size() || !*length || *length > *offset)
        return {};
      reset();
      total = *offset;
      expires = now + std::chrono::seconds(2);
    } else if (!total || now >= expires || *offset != used || *length > total - used) {
      return {};
    }
    if (!*length) {
      if (used != total || !valid({storage.data(), used}))
        return {};
      reset();
      complete = true;
      return Progress{*offset, 0};
    }
    std::copy(payload.begin(), payload.end(), storage.begin() + used);
    used += *length;
    return Progress{used, total - used};
  }
};
} // namespace gipusb
