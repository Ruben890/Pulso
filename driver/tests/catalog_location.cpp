#include "features/profiles/catalog_path.hpp"
#include <cassert>

void catalogLocationTests() {
  using catalog::Location;
  namespace fs = std::filesystem;
  const auto directory = [](const fs::path &binary) {
    return catalog::directory(binary, catalog::executableLocation(binary));
  };
  assert(directory("project/build/controllerctl") == "project/shared/compatibility");
  assert(directory("Pulso.app/Contents/MacOS/controllerctl") == "Pulso.app/Contents/Resources/compatibility");
  assert(directory("install/bin/controllerctl") == "install/compatibility");
  assert(catalog::directory("usb-adapter/lib/libusb-1.0.dylib", Location::UsbAdapter) ==
         "usb-adapter/compatibility");
}
