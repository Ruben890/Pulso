#include "features/service/access.hpp"
#include "features/service/service.hpp"
#include "infrastructure/usb/discovery.hpp"
#include <iostream>
#include <string_view>

namespace {
struct UsbContext {
  UsbContext() { check(libusb_init_context(nullptr, nullptr, 0)); }

  ~UsbContext() { libusb_exit(nullptr); }
};
} // namespace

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
