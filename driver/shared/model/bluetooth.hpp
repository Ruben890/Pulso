#pragma once
#include "../enum/bluetooth.hpp"
#include <string_view>

namespace wireless {
struct AdvertisedController {
  std::string_view name;
  ControllerModel model;
};

struct TransportName {
  std::string_view name;
  Link link;
};
} // namespace wireless
