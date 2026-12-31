#include "../../../shared/const/json/device.hpp"
#include "features/diagnostics/const/output.hpp"
#include "infrastructure/hid/native.hpp"
#include "infrastructure/json/json.hpp"
#include <filesystem>
#include <iostream>
#include <mach-o/dyld.h>
#include <spawn.h>
#include <sys/wait.h>
#include <unistd.h>
extern char **environ;

int compatibility() {
  Native native;
  std::cout << compatibilityText::transports;
  for (auto &p : native.pads) {
    auto j = p.info;
    json_object_object_del(j.get(), jsonFields::device::descriptor);
    std::cout << dump(j) << std::endl;
  }
  char path[4096];
  uint32_t size = sizeof path;
  if (_NSGetExecutablePath(path, &size))
    return 2;
  auto dir = std::filesystem::canonical(path).parent_path();
  int errors = 0;
  for (auto name : compatibilityText::probes) {
    auto file = (dir / name).string();
    pid_t pid;
    char *args[] = {file.data(), nullptr};
    if (posix_spawn(&pid, file.c_str(), nullptr, nullptr, args, environ)) {
      std::cerr << compatibilityText::missing << name << compatibilityText::buildProbes;
      errors++;
      continue;
    }
    int status;
    if (waitpid(pid, &status, 0) < 0 || !WIFEXITED(status) || WEXITSTATUS(status))
      errors++;
  }
  std::cout << compatibilityText::manual;
  return errors ? 1 : 0;
}
