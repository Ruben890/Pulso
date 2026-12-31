#include "domain/identity.hpp"
#include "features/calibration/reload.hpp"
#include "fixtures/const/paths.hpp"
#include <cassert>
#include <cstdlib>
#include <fstream>
#include <unistd.h>

void preferenceTests() {
  namespace fs = std::filesystem;
  auto pattern = fixtures::paths::profile;
  auto dir = pattern.data();
  auto path = mkdtemp(dir);
  assert(path);
  auto previous = std::getenv("HOME");
  std::string home = previous ? previous : "";
  setenv("HOME", path, 1);
  auto folder = fs::path(path) / fixtures::paths::support;
  fs::create_directories(folder);
  fs::copy_file(fixtures::paths::sharedProfile, folder / fixtures::paths::profileFile);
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
  {
    PreferenceReload reload;
    ControllerConfiguration target;
    reload.start(id, target);
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(4);
    while (!reload.apply(target) && std::chrono::steady_clock::now() < deadline)
      std::this_thread::sleep_for(std::chrono::milliseconds(10));
    assert(target.buttonMap == config.buttonMap && target.calibration.travel == config.calibration.travel);
    std::this_thread::sleep_for(std::chrono::milliseconds(1100));
    assert(!reload.apply(target));
  }
  std::ofstream(folder / fixtures::paths::profileFile)
      << R"({"buttons":[0,1,2,3,4,5,6,7,8,9],"percent":[1,2],"travel":[70,70,70,70,70,70,70,70],"triggerCurve":[99]})";
  assert(!loadPreferences(id, config));
  assert(config.buttonMap[0] == 1 && config.calibration.travel[4] == 85 &&
         config.calibration.stickRadii[0] == 3932);
  auto profile = folder / fixtures::paths::profileFile;
  const auto valid = R"({"buttons":[0,1,2,3,4,5,6,7,8,9],"percent":[1,2]})";
  std::ofstream(profile) << valid << "garbage";
  assert(!loadPreferences(id, config));
  std::ofstream(profile) << valid << std::string(65536, ' ');
  assert(!loadPreferences(id, config));
  std::ofstream(profile) << valid;
  assert(loadPreferences(id, config) && config.calibration.travel[4] == 0);
  assert(config.motorPower == 100);
  auto writePower = [&](int value, bool enabled) {
    std::ofstream(profile) << R"({"buttons":[0,1,2,3,4,5,6,7,8,9],"percent":[1,2],"vibrationStrength":)"
                           << value << R"(,"vibrationEnabled":)" << (enabled ? "true" : "false") << "}";
    return loadPreferences(id, config);
  };
  assert(writePower(35, true) && config.motorPower == 35);
  assert(!writePower(101, true) && config.motorPower == 35);
  assert(writePower(35, false) && config.motorPower == 0);
  fs::rename(profile, folder / "other");
  fs::create_symlink(folder / "other", profile);
  assert(!loadPreferences(id, config));
  if (home.empty())
    unsetenv("HOME");
  else
    setenv("HOME", home.c_str(), 1);
  fs::remove_all(path);
}
