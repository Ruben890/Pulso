#include "features/calibration/calibration.hpp"
#include <cassert>
#include <cstdlib>
#include <fstream>
#include <unistd.h>

void portPreferenceTests() {
  namespace fs = std::filesystem;
  char folder[] = "/private/tmp/pulso-port-XXXXXX";
  assert(mkdtemp(folder));
  const auto original = std::getenv("HOME");
  const std::string home = original ? original : "";
  assert(!setenv("HOME", folder, 1));
  const auto root = fs::path(folder) / "Library/Application Support/UDC";
  fs::create_directories(root / "Local");
  ControllerIdentity id;
  id.vid = 1;
  id.pid = 2;
  id.id = "123";
  ControllerConfiguration config;
  auto file = root / "1-2-port-123.json";
  auto write = [&](std::string extra) {
    std::ofstream(file) << R"({"buttons":[0,1,2,3,4,5,6,7,8,9],"percent":[3,4])" << extra << "}";
  };
  write(R"(,"triggerCurve":[2,50,100,1,60,150],"vibrationStrength":37)");
  assert(loadPreferences(id, config) && config.motorPower == 37 && config.calibration.triggerCurve[6] == 0);
  const auto initial = config;
  id.id = "456";
  assert(!loadPreferences(id, config));
  id.id = "123";
  for (auto extra : {R"(,"triggerCurve":[0,20,0,0,55,0,10])", R"(,"triggerCurve":[0,40,0,0,55,0,41])",
                     R"(,"triggerCurve":[1])", R"(,"travel":[64,65,65,65,65,65,65,65])", R"(,"travel":[1])",
                     R"(,"vibrationEnabled":1)", R"(,"vibrationStrength":-1)"}) {
    write(extra);
    assert(!loadPreferences(id, config) && config == initial);
  }
  file = root / "Local/1-2-port-123.json";
  write(R"(,"vibrationStrength":63)");
  assert(loadPreferences(id, config, PreferenceRoute::NativeUSB) && config.motorPower == 63);
  assert(!loadPreferences(id, config, PreferenceRoute::Bluetooth));
  file = root / "Local/1-2-bt-bt-123.json";
  write(R"(,"vibrationStrength":18)");
  assert(loadPreferences(id, config, PreferenceRoute::Bluetooth) && config.motorPower == 18);
  id.serial = "A";
  file = root / "Local/1-2-bt-41.json";
  write(R"(,"vibrationStrength":27)");
  assert(loadPreferences(id, config, PreferenceRoute::Bluetooth) && config.motorPower == 27);
  std::ofstream(root / "1-2-41.compensation.json")
      << R"({"vid":1,"pid":2,"serial":"A","leftYToRightXPermille":500})";
  assert(localCompensation(id) == 500);
  if (original)
    setenv("HOME", home.c_str(), 1);
  else
    unsetenv("HOME");
  fs::remove_all(folder);
}
