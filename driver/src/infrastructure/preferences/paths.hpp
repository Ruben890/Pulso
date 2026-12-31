#pragma once
#include "../../../shared/const/layout.hpp"
#include "../../../shared/enum/preference_route.hpp"
#include "domain/identity.hpp"
#include <filesystem>
#include <optional>

namespace preferences {
inline std::filesystem::path compensationPath(const std::filesystem::path &home,
                                              const ControllerIdentity &id) {
  const auto folder = home / pulso::layout::support;
  if (auto key = preferenceKey(id)) {
    const auto individual = folder / (*key + pulso::layout::compensation);
    if (std::filesystem::is_regular_file(individual))
      return individual;
  }
  return folder / (modelKey(id) + pulso::layout::json);
}

inline std::optional<std::filesystem::path> profilePath(const std::filesystem::path &home,
                                                        const ControllerIdentity &id, PreferenceRoute route) {
  auto key = preferenceKey(id);
  if (!key)
    return std::nullopt;
  auto folder = home / pulso::layout::support;
  if (route != PreferenceRoute::Driver)
    folder /= pulso::layout::local;
  if (route == PreferenceRoute::Bluetooth) {
    const auto prefix = modelKey(id) + identityFormat::separator;
    if (id.serial.empty())
      *key = prefix + identityFormat::bluetoothPort + id.id;
    else
      key->insert(prefix.size(), identityFormat::bluetooth);
  }
  return folder / (*key + pulso::layout::json);
}
} // namespace preferences
