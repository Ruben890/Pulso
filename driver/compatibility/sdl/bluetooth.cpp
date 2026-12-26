#include "domain/model.hpp"
#include "live.hpp"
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

Profiles readProfiles(std::string_view input) {
  Profiles profiles{};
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

std::string_view environment(const char *key) {
  auto value = std::getenv(key);
  return value ? value : "";
}

using Table = std::array<std::pair<uint64_t, uint8_t>, 16>;

Table readLevels(std::string_view input) {
  Table table{};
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
}

struct Snapshot {
  Profiles profiles;
  Table power;
  stickmotion::Table motion;

  static std::shared_ptr<const Snapshot> decode(std::string_view text) {
    auto a = text.find('\n');
    if (a == text.npos)
      return {};
    auto b = text.find('\n', a + 1);
    if (b == text.npos)
      return {};
    auto first = text.substr(0, a), second = text.substr(a + 1, b - a - 1), third = text.substr(b + 1);
    auto next = std::make_shared<Snapshot>(
        Snapshot{readProfiles(first), readLevels(second), stickmotion::parse(third)});
    if (!next->power.front().first || (!first.empty() && !next->profiles.front().registry) ||
        (!third.empty() && !next->motion.front().session))
      return {};
    const auto initial = readLevels(environment("PULSO_HAPTICS_V1"));
    for (auto [id, value] : next->power) {
      if (id && std::none_of(initial.begin(), initial.end(), [id](auto pair) { return pair.first == id; }))
        return {};
    }
    for (auto [id, value] : initial) {
      if (id &&
          std::none_of(next->power.begin(), next->power.end(), [id](auto pair) { return pair.first == id; }))
        return {};
    }
    const auto original = readProfiles(environment("PULSO_BLE_V1"));
    for (size_t i = 0; i < original.size(); ++i)
      if (next->profiles[i].registry != original[i].registry)
        return {};
    for (auto binding : next->motion)
      if (binding.session && std::none_of(initial.begin(), initial.end(),
                                          [binding](auto pair) { return pair.first == binding.session; }))
        return {};
    return next;
  }
};

std::shared_ptr<const Snapshot> snapshot() noexcept {
  try {
    static live::Reader<Snapshot> reader;
    return reader.snapshot();
  } catch (...) {
    return {};
  }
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
    static const Profiles original = readProfiles(environment("PULSO_BLE_V1"));
    auto latest = snapshot();
    const auto &profiles = latest ? latest->profiles : original;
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
  static const auto levels = readLevels(environment("PULSO_HAPTICS_V1"));
  auto latest = snapshot();
  const auto &powers = latest ? latest->power : levels;
  for (auto [id, power] : powers) {
    if (id != *key)
      continue;
    auto scale = [power](uint16_t value) { return uint16_t((unsigned(value) * power + 50) / 100); };
    *first = scale(*first);
    *second = scale(*second);
    return;
  }
}

extern "C" bool pulso_stick_sensor(const char *path, uint8_t *data, int size, PulsoMotionState *state,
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
  auto latest = snapshot();
  const auto &active = latest ? latest->motion : bindings;
  for (const auto &binding : active) {
    if (binding.session != *id)
      continue;
    if (!data)
      return true;
    if (size < 17 || data[0] != 1 || !state || !out)
      return false;
    stickmotion::sample(binding, data, *state, out);
    return true;
  }
  if (state)
    *state = {};
  return false;
}

extern "C" bool pulso_axes_sensor(const char *path, const int16_t *axes, unsigned buttons,
                                  PulsoMotionState *state, float *out) noexcept {
  constexpr std::string_view prefix = "DevSrvsID:";
  if (!path || !std::string_view(path).starts_with(prefix))
    return false;
  auto id = number(std::string_view(path).substr(prefix.size()));
  if (!id || !*id)
    return false;
  static const auto bindings = stickmotion::parse(environment("PULSO_STICK_V1"));
  auto latest = snapshot();
  for (const auto &binding : latest ? latest->motion : bindings) {
    if (binding.session != *id)
      continue;
    if (!axes)
      return true;
    if (!state || !out)
      return false;
    int i = binding.side ? 2 : 0;
    stickmotion::axes(binding, axes[i] / 32768., -axes[i + 1] / 32768., buttons, *state, out);
    return true;
  }
  if (state)
    *state = {};
  return false;
}
