#pragma once
#include "model.hpp"
#include <optional>

inline std::optional<std::string> preferenceKey(const ControllerIdentity &id) {
  std::string key = std::to_string(id.vid) + "-" + std::to_string(id.pid) + "-";
  if (id.serial.empty()) {
    if (id.id.empty() || id.id.size() > 20 || id.id.find_first_not_of("0123456789") != std::string::npos)
      return {};
    return key + "port-" + id.id;
  }
  if (id.serial.size() > 100)
    return {};
  constexpr char hex[] = "0123456789abcdef";
  for (unsigned char c : id.serial) {
    key += hex[c >> 4];
    key += hex[c & 15];
  }
  return key;
}
