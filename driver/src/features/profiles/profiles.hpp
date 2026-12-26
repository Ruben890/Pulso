#pragma once
#include "domain/model.hpp"
#include "infrastructure/json/json.hpp"
#include <filesystem>
#include <map>

struct Profiles {
  std::map<std::pair<int, int>, Protocol> enabled;
  std::map<std::pair<int, int>, ControllerConfiguration> settings;
  std::map<std::pair<int, int>, VirtualProfile> routes;
  Json all = array();
  Profiles();
  explicit Profiles(const std::filesystem::path &directory);
  bool allows(const ControllerDescriptor &) const;
};
