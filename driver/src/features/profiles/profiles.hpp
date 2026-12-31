#pragma once
#include "domain/model.hpp"
#include <filesystem>
#include <map>

struct Profiles {
  std::map<std::pair<int, int>, Protocol> enabled;
  std::map<std::pair<int, int>, ControllerConfiguration> settings;
  std::map<std::pair<int, int>, VirtualProfile> routes;
  Profiles();
  explicit Profiles(const std::filesystem::path &directory);

  bool allows(const ControllerDescriptor &device) const {
    auto it = enabled.find({device.identity.vid, device.identity.pid});
    return it != enabled.end() && it->second == device.protocol;
  }
};
