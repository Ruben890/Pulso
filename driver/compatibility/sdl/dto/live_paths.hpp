#pragma once
#include "../const/live_profile.hpp"
#include <filesystem>
#include <optional>
#include <string_view>

namespace live {
constexpr bool validToken(std::string_view key) noexcept {
  return key.size() == contract::tokenLength && key.find_first_not_of(contract::alphabet) == key.npos;
}

struct Paths {
  std::filesystem::path directory;
  std::filesystem::path settings;

  static std::optional<Paths> fromToken(std::string_view token) {
    if (!validToken(token))
      return std::nullopt;
    std::filesystem::path folder(contract::directoryPrefix);
    folder += token;
    return Paths{folder, folder / contract::settings};
  }
};
} // namespace live
