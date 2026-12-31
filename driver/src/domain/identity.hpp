#pragma once
#include "../../shared/const/identity.hpp"
#include "model.hpp"
#include <optional>

inline std::string modelKey(const ControllerIdentity &id) {
  return std::to_string(id.vid) + identityFormat::separator + std::to_string(id.pid);
}

inline std::optional<std::string> preferenceKey(const ControllerIdentity &id) {
  std::string key = modelKey(id) + identityFormat::separator;
  if (id.serial.empty()) {
    if (id.id.empty() || id.id.size() > identityFormat::maxDigits ||
        id.id.find_first_not_of(identityFormat::digits) != std::string::npos)
      return {};
    return key + identityFormat::port + id.id;
  }
  if (id.serial.size() > identityFormat::maxSerialBytes)
    return {};
  for (unsigned char c : id.serial) {
    key += identityFormat::hex[c >> 4];
    key += identityFormat::hex[c & 15];
  }
  return key;
}
