#pragma once
#include <Security/Security.h>
#include <dlfcn.h>
#include <filesystem>
#include <limits.h>
#include <memory>
#include <sys/socket.h>
#include <sys/un.h>
#include <unistd.h>

namespace share {
inline pid_t peer(int fd) {
  pid_t pid{};
  socklen_t len = sizeof(pid);
  return getsockopt(fd, SOL_LOCAL, LOCAL_PEERPID, &pid, &len) == 0 && len == sizeof(pid) ? pid : 0;
}

inline std::filesystem::path signedExecutable(int fd) {
  audit_token_t token{};
  socklen_t length = sizeof(token);
  if (getsockopt(fd, SOL_LOCAL, LOCAL_PEERTOKEN, &token, &length) || length != sizeof(token))
    return {};
  using Owner = std::unique_ptr<const void, decltype(&CFRelease)>;
  Owner data(CFDataCreate(nullptr, reinterpret_cast<const UInt8 *>(&token), sizeof(token)), CFRelease);
  if (!data)
    return {};
  const void *key = kSecGuestAttributeAudit, *value = data.get();
  Owner attributes(CFDictionaryCreate(nullptr, &key, &value, 1, &kCFTypeDictionaryKeyCallBacks,
                                      &kCFTypeDictionaryValueCallBacks),
                   CFRelease);
  if (!attributes)
    return {};
  SecCodeRef code{};
  if (SecCodeCopyGuestWithAttributes(nullptr, static_cast<CFDictionaryRef>(attributes.get()),
                                     kSecCSDefaultFlags, &code))
    return {};
  Owner guest(code, CFRelease);
  if (SecCodeCheckValidity(code, kSecCSDefaultFlags, nullptr))
    return {};
  CFDictionaryRef info{};
  if (SecCodeCopySigningInformation(code, kSecCSDefaultFlags, &info))
    return {};
  Owner details(info, CFRelease);
  auto url = static_cast<CFURLRef>(CFDictionaryGetValue(info, kSecCodeInfoMainExecutable));
  char path[PATH_MAX]{};
  if (!url || !CFURLGetFileSystemRepresentation(url, true, reinterpret_cast<UInt8 *>(path), sizeof(path)))
    return {};
  std::error_code error;
  return std::filesystem::canonical(path, error);
}

inline bool trustedLocation(const std::filesystem::path &image, const std::filesystem::path &server) {
  if (image.empty() || server.empty())
    return false;
  auto root = image.parent_path();
  if (root.filename() == "lib" && root.parent_path().filename() == "usb-adapter") {
    root = root.parent_path().parent_path();
    if (root.filename() == "Resources")
      root = root.parent_path() / "MacOS";
    else if (root.filename() != "build")
      root /= "bin";
  }
  if (root.filename() == "MacOS" && root.parent_path().parent_path().filename() == "ControllerAdapter.app")
    root = root.parent_path().parent_path().parent_path().parent_path() / "MacOS";
  auto adapter = root.filename() == "MacOS" ? root.parent_path() / "Helpers" : root;
  return server == root / "controllerctl" ||
         server == adapter / "ControllerAdapter.app/Contents/MacOS/controller-adapter";
}

inline bool bundledPeer(const std::filesystem::path &path) {
  Dl_info info{};
  if (!dladdr(reinterpret_cast<const void *>(&bundledPeer), &info) || !info.dli_fname)
    return false;
  std::error_code error;
  return trustedLocation(std::filesystem::canonical(info.dli_fname, error), path);
}

inline bool serverProcess(int fd) { return peer(fd) == getpid() || bundledPeer(signedExecutable(fd)); }
} // namespace share
