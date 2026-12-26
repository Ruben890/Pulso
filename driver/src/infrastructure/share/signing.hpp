#pragma once
#include <Security/Security.h>
#include <filesystem>
#include <memory>

namespace share {
using SecurityOwner = std::unique_ptr<const void, decltype(&CFRelease)>;

inline bool sameTeam(CFTypeRef local, CFTypeRef remote) noexcept {
  if (!local || !remote)
    return local == remote;
  return CFGetTypeID(local) == CFStringGetTypeID() && CFGetTypeID(remote) == CFStringGetTypeID() &&
         CFStringGetLength(static_cast<CFStringRef>(local)) > 0 && CFEqual(local, remote);
}

inline bool matchesBundleSignature(const std::filesystem::path &image, SecCodeRef guest,
                                   CFDictionaryRef details, CFURLRef executable) {
  SecurityOwner imageUrl(
      CFURLCreateFromFileSystemRepresentation(nullptr, reinterpret_cast<const UInt8 *>(image.c_str()),
                                              image.native().size(), false),
      CFRelease);
  SecStaticCodeRef own{};
  if (!imageUrl ||
      SecStaticCodeCreateWithPath(static_cast<CFURLRef>(imageUrl.get()), kSecCSDefaultFlags, &own))
    return false;
  SecurityOwner owner(own, CFRelease);
  CFDictionaryRef signing{};
  if (SecCodeCopySigningInformation(own, kSecCSSigningInformation, &signing))
    return false;
  SecurityOwner identity(signing, CFRelease);
  if (!sameTeam(CFDictionaryGetValue(signing, kSecCodeInfoTeamIdentifier),
                CFDictionaryGetValue(details, kSecCodeInfoTeamIdentifier)))
    return false;
  SecStaticCodeRef installed{};
  if (SecStaticCodeCreateWithPath(executable, kSecCSDefaultFlags, &installed))
    return false;
  SecurityOwner bundle(installed, CFRelease);
  SecRequirementRef requirement{};
  if (SecCodeCopyDesignatedRequirement(installed, kSecCSDefaultFlags, &requirement) || !requirement)
    return false;
  SecurityOwner constraint(requirement, CFRelease);
  return SecCodeCheckValidity(guest, kSecCSDefaultFlags, requirement) == errSecSuccess;
}
} // namespace share
