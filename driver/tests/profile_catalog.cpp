#include "features/profiles/profiles.hpp"
#include "features/service/service.hpp"
#include "fixtures/const/paths.hpp"
#include <cassert>
#include <fstream>
#include <unistd.h>

void profileCatalogTests() {
  namespace fs = std::filesystem;
  auto pattern = fixtures::paths::catalog;
  auto folder = pattern.data();
  assert(mkdtemp(folder));
  const fs::path root(folder);
  fs::create_directory(root / "family");
  auto file = root / "family" / "one.json";
  const std::string base =
      R"({"schemaVersion":1,"vid":1,"pid":2,"model":"demo","reference":"local","transport":"USB","validation":"fixture","virtualProfile":"CompatibilityAdapter","enabled":true,"protocol":"GIP")";
  auto write = [&](std::string extra) { std::ofstream(file) << base << extra << "}"; };
  write(R"(,"buttonMap":[9,8,7,6,5,4,3,2,1,0],"stickRadii":[3,4])");
  Profiles profiles(root);
  ControllerDescriptor d{};
  d.identity.vid = 1;
  d.identity.pid = 2;
  d.protocol = Protocol::Gip;
  assert(profiles.allows(d));
  d.profile = VirtualProfile::Automatic;
  assert(eligibleForService(profiles, d));
  d.profile = VirtualProfile::GenericHID;
  assert(eligibleForService(profiles, d));
  d.profile = VirtualProfile::CompatibilityAdapter;
  assert(!eligibleForService(profiles, d));
  assert(profiles.settings.at({1, 2}).buttonMap[0] == 9);
  d.protocol = Protocol::X360;
  assert(!profiles.allows(d));
  auto rejects = [&] {
    try {
      Profiles candidate(root);
    } catch (const std::runtime_error &) {
      return true;
    }
    return false;
  };
  fs::copy_file(file, root / "duplicate.json");
  assert(rejects());
  fs::remove(root / "duplicate.json");
  for (auto extra :
       {R"(,"buttonMap":[1,1,2,3,4,5,6,7,8,9])", R"(,"buttonMap":[1])", R"(,"stickRadii":[0,32767])",
        R"(,"stickRadii":[0,"1"])", R"(,"deadzone":0,"stickRadii":[0,0])", R"(,"deadzone":32768)"}) {
    write(extra);
    assert(rejects());
  }
  for (auto invalid : {R"(,"variant":{"command":[1]})", R"(,"variant":{"inputReports":[1,1]})",
                       R"(,"variant":{"buttons":65})", R"(,"variant":{"outputReports":[256]})",
                       R"(,"variant":{"gyro":1})"}) {
    write(invalid);
    assert(rejects());
  }
  write(
      R"(,"variant":{"manufacturer":"Example","buttons":64,"inputReports":[0,1],"motors":false},"deadzone":123)");
  assert(Profiles(root).settings.at({1, 2}).calibration.deadzone == 123);
  std::ofstream(file) << std::string(65537, ' ');
  assert(rejects());
  std::ofstream(file) << base << "}junk";
  assert(rejects());
  fs::remove_all(root);
}
