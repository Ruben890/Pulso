#include "features/calibration/calibration.hpp"
#include "../../../shared/const/environment.hpp"
#include "../../../shared/const/json/device.hpp"
#include "../../../shared/const/json/profile.hpp"
#include "infrastructure/json/bounded.hpp"
#include "infrastructure/preferences/paths.hpp"
#include <cstdlib>

int axisCompensation(const ControllerIdentity &id, const std::filesystem::path &file) {
  if (id.serial.empty() || !std::filesystem::is_regular_file(file))
    return 0;
  auto config = preferences::Input(file).parse();
  if (!json_object_is_type(config.get(), json_type_object))
    return 0;
  auto field = [&](const char *key) { return json_object_object_get(config.get(), key); };
  auto matches = [&](const char *key, int expected) {
    auto value = field(key);
    return json_object_is_type(value, json_type_int) && json_object_get_int64(value) == expected;
  };
  auto serial = field(jsonFields::device::serial);
  if (!matches(jsonFields::device::vid, id.vid) || !matches(jsonFields::device::pid, id.pid) ||
      !json_object_is_type(serial, json_type_string) || id.serial != json_object_get_string(serial))
    return 0;
  auto gain = field(jsonFields::profile::leftYToRightXPermille);
  if (!json_object_is_type(gain, json_type_int))
    return 0;
  auto n = json_object_get_int64(gain);
  if (n < -1000 || n > 1000)
    return 0;
  return int(n);
}

int localCompensation(const ControllerIdentity &id) {
  const auto home = std::getenv(pulso::env::home);
  if (!home)
    return 0;
  return axisCompensation(id, preferences::compensationPath(home, id));
}

bool loadPreferences(const ControllerIdentity &id, ControllerConfiguration &config, PreferenceRoute route) {
  const auto home = std::getenv(pulso::env::home);
  if (!home)
    return false;
  const auto path = preferences::profilePath(home, id, route);
  if (!path)
    return false;
  auto obj = preferences::Input(*path).parse();
  if (!obj || !json_object_is_type(obj.get(), json_type_object))
    return false;
  auto read = [&](const char *name, size_t count, int limit) {
    Bytes result;
    auto a = json_object_object_get(obj.get(), name);
    if (!json_object_is_type(a, json_type_array) || json_object_array_length(a) != count)
      return result;
    for (size_t i = 0; i < count; i++) {
      auto n = json_object_array_get_idx(a, i);
      if (!json_object_is_type(n, json_type_int) || json_object_get_int64(n) < 0 ||
          json_object_get_int64(n) > limit)
        return Bytes{};
      result.push_back(json_object_get_int(n));
    }
    return result;
  };
  auto map = read(jsonFields::device::buttons, 10, 9);
  auto radii = read(jsonFields::profile::percent, 2, 35);
  if (map.empty() || radii.empty())
    return false;
  unsigned seen = 0;
  for (auto b : map)
    seen |= 1u << b;
  if (seen != 1023)
    return false;
  if (json_object_object_get(obj.get(), jsonFields::profile::extraButtons)) {
    auto extra = read(jsonFields::profile::extraButtons, 54, 63);
    if (extra.empty())
      return false;
    uint64_t used = 1023;
    for (auto target : extra) {
      auto bit = uint64_t{1} << target;
      if (used & bit)
        return false;
      used |= bit;
    }
    map.insert(map.end(), extra.begin(), extra.end());
  }
  auto validated = config.calibration;
  validated.travel = {};
  validated.triggerCurve = ControllerCalibration{}.triggerCurve;
  if (json_object_object_get(obj.get(), jsonFields::profile::travel)) {
    auto travel = read(jsonFields::profile::travel, 8, 100);
    if (travel.empty())
      return false;
    for (size_t j = 0; j < travel.size(); j++)
      if (travel[j] < 65)
        return false;
    std::copy(travel.begin(), travel.end(), validated.travel.begin());
  }
  if (json_object_object_get(obj.get(), jsonFields::profile::triggerCurve)) {
    auto values = read(jsonFields::profile::triggerCurve, 7, 200);
    if (values.empty()) {
      values = read(jsonFields::profile::triggerCurve, 6, 200);
      if (!values.empty())
        values.push_back(0);
    }
    if (!values.empty() && values.back() > 40)
      return false;
    if (values.empty())
      return false;
    for (size_t i : {0, 3})
      if (values[i] > 25 || values[i + 1] < 35 || values[i + 1] > 100)
        return false;
    std::copy(values.begin(), values.end(), validated.triggerCurve.begin());
  }
  auto enabled = json_object_object_get(obj.get(), jsonFields::profile::vibrationEnabled);
  auto strength = json_object_object_get(obj.get(), jsonFields::profile::vibrationStrength);
  if (enabled && !json_object_is_type(enabled, json_type_boolean))
    return false;
  if (strength && (!json_object_is_type(strength, json_type_int) || json_object_get_int64(strength) < 1 ||
                   json_object_get_int64(strength) > 100))
    return false;
  config.motorPower = strength ? json_object_get_int(strength) : 100;
  if (enabled && !json_object_get_boolean(enabled))
    config.motorPower = 0;
  config.buttonMap = std::move(map);
  for (int i = 0; i < 2; i++)
    validated.stickRadii[i] = (radii[i] * 32768 + 50) / 100;
  config.calibration = validated;
  return true;
}
