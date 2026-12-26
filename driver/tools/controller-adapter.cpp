#include "features/profiles/profiles.hpp"
#include "features/service/access.hpp"
#include "features/service/service.hpp"
#include "infrastructure/usb/context.hpp"
#include <iostream>
#include <string_view>

int main(int argc, char **argv) {
  try {
    if (argc > 2 || (argc == 2 && std::string_view(argv[1]) != "--check"))
      return 2;
    Profiles profiles;
    requireVirtualHid();
    UsbContext usb;
    if (argc == 2) {
      std::cout << "Profiles, signature entitlement and libusb ready. Publication not tested.\n";
      return 0;
    }
    serve();
  } catch (const MissingHIDPermission &e) {
    std::cerr << e.what() << std::endl;
    return 77;
  } catch (const std::exception &e) {
    std::cerr << e.what() << std::endl;
    return 1;
  }
}
