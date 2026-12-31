#include "features/profiles/profiles.hpp"
#include "../../../shared/const/json/device.hpp"
#include "../../../shared/const/json/profile.hpp"
#include "../../../shared/const/layout.hpp"
#include "../../../shared/const/protocol_names.hpp"
#include "domain/protocol/adapter.hpp"
#include "export.hpp"
#include "features/profiles/catalog_path.hpp"
#include "features/profiles/const/errors.hpp"
#include "features/profiles/const/routes.hpp"
#include "infrastructure/json/bounded.hpp"
#include "variants.hpp"
#include <algorithm>
#include <filesystem>
#include <mach-o/dyld.h>
#include <set>
namespace fs = std::filesystem;

namespace {
fs::path defaultDirectory() {
  char path[4096];
  uint32_t size = sizeof path;
  if (_NSGetExecutablePath(path, &size))
    throw std::runtime_error(pulso::profilesErrors::executablePathTooLong);
  const auto binary = fs::canonical(path);
  return catalog::directory(binary, catalog::executableLocation(binary));
}

struct Catalog {
  decltype(Profiles::enabled) enabled;
  decltype(Profiles::settings) settings;
  decltype(Profiles::routes) routes;
  Json all = array();

  explicit Catalog(const fs::path &dir);
};

Catalog::Catalog(const fs::path &dir) {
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
    if (f.path().extension() != pulso::layout::json)
      continue;
    if (f.file_size() > 65536)
      throw std::runtime_error(pulso::profilesErrors::profileExceeds64Kib);
    auto j = preferences::Input(f.path()).parse();
    auto fail = [&]() {
      throw std::runtime_error(pulso::profilesErrors::invalidOrDuplicateProfile + f.path().string());
    };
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
    if (auto variant = json_object_object_get(j.get(), jsonFields::profile::variant)) {
      if (num(jsonFields::profile::schemaVersion) != 1)
        fail();
      catalog::validateVariant(variant);
    }
    auto route = VirtualProfile::Automatic;
    if (json_object_object_get(j.get(), jsonFields::profile::schemaVersion)) {
      if (num(jsonFields::profile::schemaVersion) != 1)
        fail();
      for (auto key :
           {jsonFields::profile::model, jsonFields::profile::reference, jsonFields::device::transport,
            jsonFields::profile::validation, jsonFields::profile::virtualProfile}) {
        auto text = field(key, json_type_string);
        if (!json_object_get_string_len(text) ||
            size_t(json_object_get_string_len(text)) != std::string_view(json_object_get_string(text)).size())
          fail();
      }
      auto text = [&](const char *key) {
        return std::string_view(json_object_get_string(field(key, json_type_string)));
      };
      auto evidence = text(jsonFields::profile::validation);
      const auto strategy = std::ranges::find(catalog::routes, text(jsonFields::profile::virtualProfile),
                                              &catalog::ProfileEntry::name);
      if (strategy == std::end(catalog::routes))
        fail();
      route = strategy->route;
      if (text(jsonFields::device::transport) != catalog::usb ||
          (evidence != catalog::pending && evidence != catalog::fixture))
        fail();
    }
    auto key = std::pair{num(jsonFields::device::vid), num(jsonFields::device::pid)};
    if (!seen.insert(key).second)
      fail();
    std::string name = json_object_get_string(field(jsonFields::device::protocol, json_type_string));
    if (name.size() !=
        size_t(json_object_get_string_len(field(jsonFields::device::protocol, json_type_string))))
      fail();
    const auto p = protocolNames::decode(name);
    ControllerConfiguration config;
    if (json_object_object_get(j.get(), jsonFields::profile::deadzone)) {
      config.calibration.deadzone = num(jsonFields::profile::deadzone);
      if (config.calibration.deadzone > 32767)
        fail();
    }
    if (json_object_object_get(j.get(), jsonFields::profile::stickRadii)) {
      auto radii = field(jsonFields::profile::stickRadii, json_type_array);
      if (json_object_array_length(radii) != 2 ||
          json_object_object_get(j.get(), jsonFields::profile::deadzone))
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
    if (json_object_object_get(j.get(), jsonFields::profile::buttonMap)) {
      auto list = field(jsonFields::profile::buttonMap, json_type_array);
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
    if (json_object_get_boolean(field(jsonFields::device::enabled, json_type_boolean))) {
      if (p != Protocol::Gip && p != Protocol::X360)
        fail();
      enabled[key] = p;
    } else if (name != protocolNames::encode(p))
      fail();
    append(all, j);
  }
}

} // namespace

Profiles::Profiles() : Profiles(defaultDirectory()) {}

Profiles::Profiles(const fs::path &dir) {
  Catalog loaded(dir);
  enabled = std::move(loaded.enabled);
  settings = std::move(loaded.settings);
  routes = std::move(loaded.routes);
}

std::string validatedProfileCatalog() { return dump(Catalog(defaultDirectory()).all); }
