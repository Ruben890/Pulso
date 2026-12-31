#include "fixtures/const/paths.hpp"
#include "infrastructure/preferences/paths.hpp"
#include <cassert>
#include <cstdlib>
#include <fstream>
#include <unistd.h>

void preferencePathTests() {
  namespace fs = std::filesystem;
  auto pattern = fixtures::paths::preferences;
  auto folder = pattern.data();
  assert(mkdtemp(folder));
  const auto root = fs::path(folder) / fixtures::paths::support;
  fs::create_directories(root);
  ControllerIdentity id;
  id.vid = 1;
  id.pid = 2;
  id.serial = "A";
  const auto model = root / fixtures::paths::modelFile;
  const auto individual = root / fixtures::paths::individual;
  std::ofstream(model) << "{}";
  assert(preferences::compensationPath(folder, id) == model);
  std::ofstream(individual) << "{}";
  assert(preferences::compensationPath(folder, id) == individual);
  assert(preferences::profilePath(folder, id, PreferenceRoute::Driver) ==
         root / fixtures::paths::profileFile);
  assert(preferences::profilePath(folder, id, PreferenceRoute::Bluetooth) ==
         root / fixtures::paths::bluetoothFile);
  id.serial.clear();
  id.id = "../";
  assert(!preferences::profilePath(folder, id, PreferenceRoute::Driver));
  fs::remove_all(folder);
}
