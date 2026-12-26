#include "domain/model.hpp"
#include "stick_motion.hpp"
#include <array>
#include <charconv>
#include <cstdlib>
#include <optional>
#include <string_view>

namespace {
struct Profile {
  uint64_t registry{};
  ControllerConfiguration config;
};

using Profiles = std::array<Profile, 8>;

std::optional<uint64_t> number(std::string_view token) {
  if (token.empty())
    return {};
  uint64_t value{};
  auto end = token.data() + token.size();
  auto result = std::from_chars(token.data(), end, value);
  if (result.ec != std::errc{} || result.ptr != end)
    return {};
  return value;
}

Profiles readProfiles() {
  Profiles profiles{};
  auto raw = std::getenv("PULSO_BLE_V1");
  if (!raw)
    return {};
  std::string_view input(raw);
  if (input.size() > 4096)
    return {};
  for (auto &profile : profiles) {
    if (input.empty())
      return profiles;
    auto end = input.find(';');
    if (end == input.npos)
      return {};
    auto row = input.substr(0, end);
    input.remove_prefix(end + 1);
    if (row.empty() || row.back() == ',')
      return {};
    auto read = [&]() {
      auto split = row.find(',');
      auto token = row.substr(0, split);
      row.remove_prefix(split == row.npos ? row.size() : split + 1);
      return number(token);
    };
    auto id = read();
    if (!id || !*id)
      return {};
    for (const auto &other : profiles)
      if (other.registry == *id)
        return {};
    profile.registry = *id;
    auto &c = profile.config.calibration;
    for (auto &radius : c.stickRadii) {
      auto value = read();
      if (!value || *value > 35)
        return {};
      radius = int((*value * 32768 + 50) / 100);
    }
    for (auto &limit : c.travel) {
      auto value = read();
      if (!value || *value < 65 || *value > 100)
        return {};
      limit = uint8_t(*value);
    }
    constexpr std::array<unsigned, 7> bounds{25, 100, 200, 25, 100, 200, 40};
    for (size_t i = 0; i < bounds.size(); ++i) {
      auto value = read();
      if (!value || *value > bounds[i] || ((i == 1 || i == 4) && *value < 35))
        return {};
      c.triggerCurve[i] = uint8_t(*value);
    }
    unsigned used = 0;
    for (unsigned i = 0; i < 10; ++i) {
      auto value = read();
      if (!value || *value >= 10 || (used & (1u << *value)))
        return {};
      used |= 1u << *value;
      profile.config.buttonMap.push_back(uint8_t(*value));
    }
    if (!row.empty())
      return {};
  }
  if (!input.empty())
    return {};
  return profiles;
}

void apply(uint8_t *data, const ControllerConfiguration &config) {
  auto read = [&](size_t offset) { return int(data[offset]) | (int(data[offset + 1]) << 8); };
  auto write = [&](size_t offset, int value) {
    data[offset] = uint8_t(value);
    data[offset + 1] = uint8_t(value >> 8);
  };
  ControllerState state;
  for (size_t i = 0; i < 4; ++i) {
    int raw = read(1 + 2 * i);
    state.axes[i] = int16_t(i % 2 ? 32767 - raw : raw - 32768);
  }
  for (size_t i = 0; i < 2; ++i) {
    auto value = read(9 + 2 * i);
    if (value > 1023)
      return;
    state.triggers[i] = uint16_t(value);
  }
  constexpr std::array<unsigned, 10> bits{0, 1, 3, 4, 6, 7, 13, 14, 11, 10};
  auto buttons = read(14);
  for (size_t i = 0; i < bits.size(); ++i)
    if (buttons & (1 << bits[i]))
      state.buttons |= uint16_t(1u << i);
  const auto result = calibrated(state, config);
  for (size_t i = 0; i < 4; ++i)
    write(1 + 2 * i, i % 2 ? 32767 - result.axes[i] : 32768 + result.axes[i]);
  for (size_t i = 0; i < 2; ++i)
    write(9 + 2 * i, result.triggers[i]);
  for (size_t i = 0; i < bits.size(); ++i) {
    buttons &= ~(1 << bits[i]);
    if (result.buttons & (1u << i))
      buttons |= 1 << bits[i];
  }
  write(14, buttons);
}
} // namespace

extern "C" void pulso_xbox_ble(const char *path, uint8_t *data, int size) noexcept {
  if (!path || !data || size < 17 || data[0] != 1)
    return;
  constexpr std::string_view prefix = "DevSrvsID:";
  std::string_view device(path);
  if (!device.starts_with(prefix))
    return;
  auto id = number(device.substr(prefix.size()));
  if (!id || !*id)
    return;
  try {
    static const Profiles profiles = readProfiles();
    for (const auto &profile : profiles) {
      if (profile.registry == *id) {
        apply(data, profile.config);
        return;
      }
    }
  } catch (...) {
    // Keep native input when the optional configuration cannot be initialized.
  }
}

extern "C" void pulso_motor_power(const char *path, uint16_t *first, uint16_t *second) noexcept {
  constexpr std::string_view prefix = "DevSrvsID:";
  if (!path || !first || !second || !std::string_view(path).starts_with(prefix))
    return;
  const auto key = number(std::string_view(path).substr(prefix.size()));
  if (!key || !*key)
    return;
  using Table = std::array<std::pair<uint64_t, uint8_t>, 16>;
  static const auto levels = []() -> Table {
    Table table{};
    auto raw = std::getenv("PULSO_HAPTICS_V1");
    if (!raw)
      return {};
    std::string_view input(raw);
    if (input.size() > 512)
      return {};
    for (auto &entry : table) {
      if (input.empty())
        break;
      auto end = input.find(';');
      auto separator = input.find(',');
      if (end == input.npos || separator >= end)
        return {};
      auto id = number(input.substr(0, separator));
      auto level = number(input.substr(separator + 1, end - separator - 1));
      if (!id || !*id || !level || *level > 100)
        return {};
      for (auto other : table)
        if (other.first == *id)
          return {};
      entry = {*id, uint8_t(*level)};
      input.remove_prefix(end + 1);
    }
    return input.empty() ? table : Table{};
  }();
  for (auto [id, power] : levels) {
    if (id != *key)
      continue;
    auto scale = [power](uint16_t value) { return uint16_t((unsigned(value) * power + 50) / 100); };
    *first = scale(*first);
    *second = scale(*second);
    return;
  }
}

extern "C" bool pulso_stick_sensor(const char *path, const uint8_t *data, int size, uint8_t *state,
                                   float *out) noexcept {
  constexpr std::string_view prefix = "DevSrvsID:";
  if (!path || !std::string_view(path).starts_with(prefix))
    return false;
  const auto id = number(std::string_view(path).substr(prefix.size()));
  if (!id || !*id)
    return false;
  static const auto bindings = [] {
    auto env = std::getenv("PULSO_STICK_V1");
    return stickmotion::parse(env ? env : "");
  }();
  for (const auto &binding : bindings) {
    if (binding.session != *id)
      continue;
    if (!data)
      return true;
    if (size < 17 || data[0] != 1 || !state || !out)
      return false;
    stickmotion::sample(binding, data, *state, out);
    return true;
  }
  return false;
}
