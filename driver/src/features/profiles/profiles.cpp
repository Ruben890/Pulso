#include "profiles.hpp"
#include "domain/protocol/adapter.hpp"
#include "infrastructure/json/bounded.hpp"
#include "variants.hpp"
#include <filesystem>
#include <mach-o/dyld.h>
#include <set>
namespace fs = std::filesystem;

namespace {
fs::path defaultDirectory() {
  char path[4096];
  uint32_t size = sizeof path;
  if (_NSGetExecutablePath(path, &size))
    throw std::runtime_error("Executable path too long");
  auto root = fs::canonical(path).parent_path().parent_path();
  auto dir = root / "compatibility";
  if (fs::canonical(path).parent_path().filename() == "build")
    dir = root / "shared" / "compatibility";
  if (root.filename() == "Contents")
    dir = root / "Resources" / "compatibility";
  return dir;
}
} // namespace

Profiles::Profiles() : Profiles(defaultDirectory()) {}

Profiles::Profiles(const fs::path &dir) {
  std::set<std::pair<int, int>> seen;
  std::vector<fs::directory_entry> files;
  for (const auto &entry : fs::directory_iterator(dir)) {
    if (entry.is_symlink())
      continue;
    if (entry.is_directory()) {
      for (const auto &item : fs::directory_iterator(entry))
        if (!item.is_symlink() && item.is_regular_file())
          files.push_back(item);
    } else if (entry.is_regular_file())
      files.push_back(entry);
  }
  for (const auto &f : files) {
    if (f.path().extension() != ".json")
      continue;
    if (f.file_size() > 65536)
      throw std::runtime_error("Profile exceeds 64 KiB");
    auto j = preferences::Input(f.path()).parse();
    auto fail = [&]() { throw std::runtime_error("Invalid or duplicate profile " + f.path().string()); };
    if (!json_object_is_type(j.get(), json_type_object))
      fail();
    auto field = [&](const char *k, json_type type) {
      auto v = json_object_object_get(j.get(), k);
      if (!json_object_is_type(v, type))
        fail();
      return v;
    };
    auto num = [&](const char *k) {
      auto n = json_object_get_int(field(k, json_type_int));
      if (n < 0 || n > 65535)
        fail();
      return n;
    };
    if (auto variant = json_object_object_get(j.get(), "variant")) {
      if (num("schemaVersion") != 1)
        fail();
      catalog::validateVariant(variant);
    }
    auto route = VirtualProfile::Automatic;
    if (json_object_object_get(j.get(), "schemaVersion")) {
      if (num("schemaVersion") != 1)
        fail();
      for (auto key : {"model", "reference", "transport", "validation", "virtualProfile"}) {
        auto text = field(key, json_type_string);
        if (!json_object_get_string_len(text) ||
            size_t(json_object_get_string_len(text)) != std::string_view(json_object_get_string(text)).size())
          fail();
      }
      constexpr std::string_view usb = "USB", pending = "pending", fixture = "fixture";
      auto text = [&](const char *key) {
        return std::string_view(json_object_get_string(field(key, json_type_string)));
      };
      auto evidence = text("validation");
      static const std::map<std::string_view, VirtualProfile> strategies{
          {"Automatic", VirtualProfile::Automatic},
          {"GenericHID", VirtualProfile::GenericHID},
          {"NativePassthrough", VirtualProfile::NativePassthrough},
          {"MonitorOnly", VirtualProfile::MonitorOnly},
          {"CompatibilityAdapter", VirtualProfile::CompatibilityAdapter}};
      auto strategy = strategies.find(text("virtualProfile"));
      if (strategy == strategies.end())
        fail();
      route = strategy->second;
      if (text("transport") != usb || (evidence != pending && evidence != fixture))
        fail();
    }
    auto key = std::pair{num("vid"), num("pid")};
    if (!seen.insert(key).second)
      fail();
    std::string name = json_object_get_string(field("protocol", json_type_string));
    if (name.size() != size_t(json_object_get_string_len(field("protocol", json_type_string))))
      fail();
    Protocol p{};
    for (size_t i = 0; i < names.size(); i++)
      if (name == names[i])
        p = Protocol(i);
    ControllerConfiguration config;
    if (json_object_object_get(j.get(), "deadzone")) {
      config.calibration.deadzone = num("deadzone");
      if (config.calibration.deadzone > 32767)
        fail();
    }
    if (json_object_object_get(j.get(), "stickRadii")) {
      auto radii = field("stickRadii", json_type_array);
      if (json_object_array_length(radii) != 2 || json_object_object_get(j.get(), "deadzone"))
        fail();
      for (size_t i = 0; i < 2; i++) {
        auto radius = json_object_array_get_idx(radii, i);
        if (!json_object_is_type(radius, json_type_int))
          fail();
        int value = json_object_get_int(radius);
        if (value < 0 || value >= 32767)
          fail();
        config.calibration.stickRadii[i] = value;
      }
    }
    if (json_object_object_get(j.get(), "buttonMap")) {
      auto list = field("buttonMap", json_type_array);
      if (p != Protocol::Gip && p != Protocol::X360)
        fail();
      int count = (p == Protocol::Gip ? gip() : xbox360()).capabilities().buttons;
      if (json_object_array_length(list) != size_t(count))
        fail();
      std::set<int> used;
      for (int k = 0; k < count; k++) {
        auto item = json_object_array_get_idx(list, k);
        if (!json_object_is_type(item, json_type_int))
          fail();
        int index = json_object_get_int(item);
        if (index < 0 || index >= count || !used.insert(index).second)
          fail();
        config.buttonMap.push_back(index);
      }
    }
    settings[key] = config;
    routes[key] = route;
    if (json_object_get_boolean(field("enabled", json_type_boolean))) {
      if (p != Protocol::Gip && p != Protocol::X360)
        fail();
      enabled[key] = p;
    } else if (name != names[int(p)])
      fail();
    append(all, j);
  }
}

bool Profiles::allows(const ControllerDescriptor &d) const {
  auto it = enabled.find({d.identity.vid, d.identity.pid});
  return it != enabled.end() && it->second == d.protocol;
}
