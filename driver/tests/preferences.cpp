#include "domain/identity.hpp"
#include "features/calibration/calibration.hpp"
#include <cassert>
#include <cstdlib>
#include <unistd.h>

void preferenceTests() {
  namespace fs = std::filesystem;
  char dir[] = "/private/tmp/pulso-profile-XXXXXX";
  auto path = mkdtemp(dir);
  assert(path);
  auto previous = std::getenv("HOME");
  std::string home = previous ? previous : "";
  setenv("HOME", path, 1);
  auto folder = fs::path(path) / "Library/Application Support/UDC";
  fs::create_directories(folder);
  fs::copy_file("shared/fixtures/preferences.json", folder / "1-2-41.json");
  ControllerConfiguration config;
  ControllerIdentity id;
  id.vid = 1;
  id.pid = 2;
  id.id = "123";
  assert(preferenceKey(id) == "1-2-port-123");
  id.id = "../";
  assert(!preferenceKey(id));
  id.serial = "B";
  assert(!loadPreferences(id, config));
  id.serial = "A";
  assert(loadPreferences(id, config));
  assert(config.buttonMap[0] == 1 && config.calibration.travel[4] == 85);
  assert(config.calibration.stickRadii[0] == 3932 && config.calibration.stickRadii[1] == 4915);
  if (home.empty())
    unsetenv("HOME");
  else
    setenv("HOME", home.c_str(), 1);
  fs::remove_all(path);
}
