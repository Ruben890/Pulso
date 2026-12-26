#include "calibration.hpp"
#include "domain/identity.hpp"
#include "infrastructure/json/bounded.hpp"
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
  auto serial = field("serial");
  if (!matches("vid", id.vid) || !matches("pid", id.pid) || !json_object_is_type(serial, json_type_string) ||
      id.serial != json_object_get_string(serial))
    return 0;
  auto gain = field("leftYToRightXPermille");
  if (!json_object_is_type(gain, json_type_int))
    return 0;
  auto n = json_object_get_int64(gain);
  if (n < -1000 || n > 1000)
    return 0;
  return int(n);
}

int localCompensation(const ControllerIdentity &id) {
  auto home = std::getenv("HOME");
  if (!home)
    return 0;
  auto path = std::filesystem::path(home) / "Library/Application Support/UDC" /
              (std::to_string(id.vid) + "-" + std::to_string(id.pid) + ".json");
  if (auto key = preferenceKey(id)) {
    auto individual = path.parent_path() / (*key + ".compensation.json");
    if (std::filesystem::is_regular_file(individual))
      return axisCompensation(id, individual);
  }
  return axisCompensation(id, path);
}

bool loadPreferences(const ControllerIdentity &id, ControllerConfiguration &config, PreferenceRoute route) {
  auto home = std::getenv("HOME");
  auto key = preferenceKey(id);
  if (!home || !key)
    return false;
  auto folder = std::filesystem::path(home) / "Library/Application Support/UDC";
  if (route != PreferenceRoute::Driver)
    folder /= "Local";
  if (route == PreferenceRoute::Bluetooth) {
    auto prefix = std::to_string(id.vid) + "-" + std::to_string(id.pid) + "-";
    if (id.serial.empty())
      *key = prefix + "bt-bt-" + id.id;
    else
      key->insert(prefix.size(), "bt-");
  }
  auto path = folder / (*key + ".json");
  auto obj = preferences::Input(path).parse();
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
  auto map = read("buttons", 10, 9);
  auto radii = read("percent", 2, 35);
  if (map.empty() || radii.empty())
    return false;
  unsigned seen = 0;
  for (auto b : map)
    seen |= 1u << b;
  if (seen != 1023)
    return false;
  if (json_object_object_get(obj.get(), "extraButtons")) {
    auto extra = read("extraButtons", 54, 63);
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
  if (json_object_object_get(obj.get(), "travel")) {
    auto travel = read("travel", 8, 100);
    if (travel.empty())
      return false;
    for (size_t j = 0; j < travel.size(); j++)
      if (travel[j] < 65)
        return false;
    std::copy(travel.begin(), travel.end(), validated.travel.begin());
  }
  if (json_object_object_get(obj.get(), "triggerCurve")) {
    auto values = read("triggerCurve", 7, 200);
    if (values.empty()) {
      values = read("triggerCurve", 6, 200);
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
  auto enabled = json_object_object_get(obj.get(), "vibrationEnabled");
  auto strength = json_object_object_get(obj.get(), "vibrationStrength");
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
