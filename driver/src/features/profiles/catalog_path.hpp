#pragma once
#include "../../../shared/const/layout.hpp"
#include "enum/catalog_location.hpp"
#include <filesystem>

namespace catalog {
inline Location executableLocation(const std::filesystem::path &binary) {
  const auto directory = binary.parent_path();
  if (directory.parent_path().filename() == pulso::layout::contents)
    return Location::Application;
  if (directory.filename() == pulso::layout::build)
    return Location::Build;
  return Location::Installed;
}

inline std::filesystem::path directory(const std::filesystem::path &binary, Location location) {
  auto root = binary.parent_path().parent_path();
  switch (location) {
  case Location::Application:
    root /= pulso::layout::resources;
    break;
  case Location::Build:
    root /= pulso::layout::shared;
    break;
  case Location::Installed:
  case Location::UsbAdapter:
    break;
  }
  return root / pulso::layout::compatibility;
}
} // namespace catalog
