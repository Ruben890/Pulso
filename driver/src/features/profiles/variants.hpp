#pragma once
#include "infrastructure/json/json.hpp"
#include <algorithm>
#include <array>
#include <bitset>
#include <stdexcept>
#include <string_view>

namespace catalog {
// Variant metadata describes evidence only. It never supplies output payloads or access policy.
inline void validateVariant(json_object *variant) {
  if (!json_object_is_type(variant, json_type_object) || !json_object_object_length(variant))
    throw std::runtime_error("Empty catalog variant");
  constexpr std::array<std::string_view, 8> flags{"battery", "motors", "triggerMotors", "adaptiveTriggers",
                                                  "led",     "gyro",   "accelerometer", "touchpad"};
  json_object_object_foreach(variant, key, value) {
    std::string_view name(key);
    if (name == "manufacturer" || name == "firmware") {
      if (json_object_is_type(value, json_type_string)) {
        auto length = json_object_get_string_len(value);
        if (length > 0 && length <= 128 &&
            std::string_view(json_object_get_string(value)).size() == size_t(length))
          continue;
      }
    } else if (name == "interfaceClass" || name == "buttons") {
      if (json_object_is_type(value, json_type_int)) {
        auto number = json_object_get_int64(value);
        if (number >= 0 && number <= (name == "buttons" ? 64 : 255))
          continue;
      }
    } else if (name == "inputReports" || name == "outputReports") {
      if (json_object_is_type(value, json_type_array) && json_object_array_length(value) <= 256) {
        std::bitset<256> seen;
        for (size_t i = 0; i < json_object_array_length(value); ++i) {
          auto item = json_object_array_get_idx(value, i);
          if (!json_object_is_type(item, json_type_int))
            throw std::runtime_error("Invalid report ID type");
          auto id = json_object_get_int64(item);
          if (id < 0 || id > 255 || seen[id])
            throw std::runtime_error("Invalid report ID");
          seen.set(id);
        }
        continue;
      }
    } else if (std::find(flags.begin(), flags.end(), name) != flags.end() &&
               json_object_is_type(value, json_type_boolean))
      continue;
    throw std::runtime_error("Invalid catalog metadata");
  }
}
} // namespace catalog
