#pragma once
#include "features/profiles/const/errors.hpp"
#include "features/profiles/const/variant_fields.hpp"
#include "infrastructure/json/json.hpp"
#include <algorithm>
#include <bitset>
#include <stdexcept>
#include <string_view>

namespace catalog {
// Variant metadata describes evidence only. It never supplies output payloads or access policy.
inline void validateVariant(json_object *variant) {
  if (!json_object_is_type(variant, json_type_object) || !json_object_object_length(variant))
    throw std::runtime_error(pulso::profilesErrors::emptyCatalogVariant);
  json_object_object_foreach(variant, key, value) {
    std::string_view name(key);
    if (name == field::manufacturer || name == field::firmware) {
      if (json_object_is_type(value, json_type_string)) {
        auto length = json_object_get_string_len(value);
        if (length > 0 && length <= 128 &&
            std::string_view(json_object_get_string(value)).size() == size_t(length))
          continue;
      }
    } else if (name == field::interfaceClass || name == field::buttons) {
      if (json_object_is_type(value, json_type_int)) {
        auto number = json_object_get_int64(value);
        if (number >= 0 && number <= (name == field::buttons ? 64 : 255))
          continue;
      }
    } else if (name == field::inputReports || name == field::outputReports) {
      if (json_object_is_type(value, json_type_array) && json_object_array_length(value) <= 256) {
        std::bitset<256> seen;
        for (size_t i = 0; i < json_object_array_length(value); ++i) {
          auto item = json_object_array_get_idx(value, i);
          if (!json_object_is_type(item, json_type_int))
            throw std::runtime_error(pulso::profilesErrors::invalidReportIdType);
          auto id = json_object_get_int64(item);
          if (id < 0 || id > 255 || seen[id])
            throw std::runtime_error(pulso::profilesErrors::invalidReportId);
          seen.set(id);
        }
        continue;
      }
    } else if (std::find(field::flags.begin(), field::flags.end(), name) != field::flags.end() &&
               json_object_is_type(value, json_type_boolean))
      continue;
    throw std::runtime_error(pulso::profilesErrors::invalidCatalogMetadata);
  }
}
} // namespace catalog
