#pragma once
#include "domain/model.hpp"
#include <optional>
#include <span>

struct Adapter {
  virtual ~Adapter() = default;
  virtual Protocol kind() const = 0;
  virtual bool match(const Interface &) const = 0;
  virtual std::optional<ControllerState> parse(std::span<const uint8_t>) const = 0;

  virtual ControllerOutputReport initialize() const { return {}; }

  virtual ControllerCapabilities capabilities() const = 0;

  virtual ControllerOutputReport rumble(uint8_t, uint8_t) const { return {}; }

  virtual ControllerOutputReport led(uint8_t) const { return {}; }
};

const Adapter *probe(const Interface &);
const Adapter &gip();
const Adapter &xbox360();

inline uint16_t word(std::span<const uint8_t> b, size_t i) { return b[i] | (b[i + 1] << 8); }

inline uint8_t direction(int mask) {
  constexpr uint8_t hats[] = {8, 0, 4, 8, 6, 7, 5, 8, 2, 1, 3, 8, 8, 8, 8, 8};
  return hats[mask & 15];
}
