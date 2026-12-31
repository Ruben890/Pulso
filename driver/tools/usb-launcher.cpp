#include "../shared/const/layout.hpp"
#include "const/launcher.hpp"
#include <CoreFoundation/CoreFoundation.h>
#include <filesystem>
#include <iostream>
#include <libproc.h>
#include <mach-o/dyld.h>
#include <string>
#include <unistd.h>
#include <vector>

namespace {
bool alreadyRunning(const std::filesystem::path &app) {
  auto url = CFURLCreateFromFileSystemRepresentation(nullptr, reinterpret_cast<const UInt8 *>(app.c_str()),
                                                     app.string().size(), true);
  auto bundle = url ? CFBundleCreate(nullptr, url) : nullptr;
  if (url)
    CFRelease(url);
  auto binary = bundle ? CFBundleCopyExecutableURL(bundle) : nullptr;
  if (bundle)
    CFRelease(bundle);
  UInt8 buffer[PATH_MAX]{};
  bool valid = binary && CFURLGetFileSystemRepresentation(binary, true, buffer, sizeof buffer);
  if (binary)
    CFRelease(binary);
  if (!valid)
    throw std::runtime_error(launcher::missingExecutable);
  auto target = std::filesystem::canonical(reinterpret_cast<const char *>(buffer));
  if (target.parent_path() != app / launcher::bundleBinary || access(target.c_str(), X_OK) != 0)
    throw std::runtime_error(launcher::invalidExecutable);
  int size = proc_listallpids(nullptr, 0);
  if (size <= 0)
    throw std::runtime_error(launcher::processError);
  std::vector<pid_t> pids(size + 128);
  int count = proc_listallpids(pids.data(), pids.size() * sizeof(pid_t));
  if (count < 0)
    throw std::runtime_error(launcher::processError);
  for (int i = 0; i < count; i++) {
    char path[PROC_PIDPATHINFO_MAXSIZE]{};
    if (proc_pidpath(pids[i], path, sizeof path) > 0 && target == path)
      return true;
  }
  return false;
}
} // namespace

int main(int argc, char **argv) try {
  namespace fs = std::filesystem;
  if (argc != 2 || fs::path(argv[1]).extension() != launcher::extension) {
    std::cerr << launcher::usage;
    return 2;
  }
  auto app = fs::canonical(argv[1]);
  if (app.extension() != launcher::extension || !fs::is_regular_file(app / launcher::bundleInfo))
    throw std::runtime_error(launcher::invalidBundle);
  char executable[4096];
  uint32_t capacity = sizeof executable;
  if (_NSGetExecutablePath(executable, &capacity))
    return 1;
  auto root = fs::canonical(executable).parent_path();
  if (root.filename() == pulso::layout::macOS && root.parent_path().filename() == pulso::layout::contents)
    root = root.parent_path() / pulso::layout::resources;
  const auto libs = root / pulso::layout::adapter / pulso::layout::lib;
  if (libs.string().find(':') != std::string::npos)
    return 1;
  if (!fs::is_regular_file(fs::path(libs) / pulso::layout::usbLibrary)) {
    std::cerr << launcher::missingAdapter;
    return 1;
  }
  std::string setting = std::string(launcher::fallbackPath) + libs.string();

  if (alreadyRunning(app)) {
    std::cerr << app.filename() << launcher::alreadyOpen;
    return 3;
  }
  execl(launcher::openPath, launcher::openCommand, launcher::appFlag, app.c_str(), launcher::envFlag,
        setting.c_str(), nullptr);
  perror(launcher::openCommand);
  return 1;
} catch (const std::exception &error) {

  std::cerr << error.what() << "\n";
  return 1;
}
