#pragma once
#include "infrastructure/json/json.hpp"
#include <Security/Security.h>
#include <stdexcept>

namespace diagnostics {
inline Json signature() {
  using Resource = std::unique_ptr<const void, decltype(&CFRelease)>;
  SecCodeRef code{};
  if (SecCodeCopySelf(kSecCSDefaultFlags, &code))
    throw std::runtime_error("Cannot inspect current executable");
  Resource process(code, CFRelease);
  CFDictionaryRef info{};
  if (SecCodeCopySigningInformation(code, kSecCSSigningInformation, &info))
    throw std::runtime_error("Cannot read signature");
  Resource signing(info, CFRelease);
  auto result = object();
  put(result, "scope", "controllerctl");
  put(result, "valid", int(SecCodeCheckValidity(code, kSecCSDefaultFlags, nullptr) == errSecSuccess));
  put(result, "hasTeam", int(CFDictionaryContainsKey(info, kSecCodeInfoTeamIdentifier)));
  auto identifier = static_cast<CFStringRef>(CFDictionaryGetValue(info, kSecCodeInfoIdentifier));
  char name[512]{};
  if (identifier && CFStringGetCString(identifier, name, sizeof name, kCFStringEncodingUTF8))
    put(result, "identifier", name);
  return result;
}
} // namespace diagnostics
