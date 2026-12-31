#pragma once
#include "../../../shared/const/json/diagnostic.hpp"
#include "../../../shared/const/layout.hpp"
#include "const/errors.hpp"
#include "infrastructure/json/json.hpp"
#include <Security/Security.h>
#include <stdexcept>

namespace diagnostics {
inline Json signature() {
  using Resource = std::unique_ptr<const void, decltype(&CFRelease)>;
  SecCodeRef code{};
  if (SecCodeCopySelf(kSecCSDefaultFlags, &code))
    throw std::runtime_error(pulso::cliErrors::cannotInspectCurrentExecutable);
  Resource process(code, CFRelease);
  CFDictionaryRef info{};
  if (SecCodeCopySigningInformation(code, kSecCSSigningInformation, &info))
    throw std::runtime_error(pulso::cliErrors::cannotReadSignature);
  Resource signing(info, CFRelease);
  auto result = object();
  put(result, jsonFields::diagnostic::scope, pulso::layout::controller);
  put(result, jsonFields::diagnostic::valid,
      int(SecCodeCheckValidity(code, kSecCSDefaultFlags, nullptr) == errSecSuccess));
  put(result, jsonFields::diagnostic::hasTeam,
      int(CFDictionaryContainsKey(info, kSecCodeInfoTeamIdentifier)));
  auto identifier = static_cast<CFStringRef>(CFDictionaryGetValue(info, kSecCodeInfoIdentifier));
  char name[512]{};
  if (identifier && CFStringGetCString(identifier, name, sizeof name, kCFStringEncodingUTF8))
    put(result, jsonFields::diagnostic::identifier, name);
  return result;
}
} // namespace diagnostics
