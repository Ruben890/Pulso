#pragma once
#include "const/format.hpp"
#include <json-c/json.h>
#include <memory>
#include <string>
using Json = std::shared_ptr<json_object>;

inline Json own(json_object *j) { return Json(j, json_object_put); }

inline Json object() { return own(json_object_new_object()); }

inline Json array() { return own(json_object_new_array()); }

inline void put(Json j, const char *k, int n) { json_object_object_add(j.get(), k, json_object_new_int(n)); }

inline void put(Json j, const char *k, const std::string &v) {
  json_object_object_add(j.get(), k, json_object_new_string(v.c_str()));
}

inline void put(Json j, const char *k, Json v) {
  json_object_object_add(j.get(), k, json_object_get(v.get()));
}

inline void append(Json a, Json v) { json_object_array_add(a.get(), json_object_get(v.get())); }

inline std::string dump(Json j) { return json_object_to_json_string_ext(j.get(), JSON_C_TO_STRING_PRETTY); }

inline std::string hexBytes(const unsigned char *p, int n) {
  std::string s;
  while (n-- > 0) {
    char b[3];
    snprintf(b, sizeof b, jsonFormat::hexByte, *p++);
    s += b;
  }
  return s;
}
