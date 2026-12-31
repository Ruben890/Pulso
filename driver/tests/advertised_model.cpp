#include "domain/bluetooth.hpp"
#include <cassert>

void advertisedModelTests() {
  using namespace wireless;
  static_assert(advertisedModel(true, "Xbox Wireless Controller") == ControllerModel::Xbox);
  static_assert(advertisedModel(true, "Xbox Elite Wireless Controller") == ControllerModel::XboxElite);
  static_assert(advertisedModel(true, "DualSense Wireless Controller") == ControllerModel::DualSense);
  static_assert(advertisedModel(true, "DualSense Edge Wireless Controller") ==
                ControllerModel::DualSenseEdge);
  static_assert(advertisedModel(true, "Nintendo Switch Pro Controller") == ControllerModel::SwitchPro);
  static_assert(advertisedModel(true, "Joy-Con (L)") == ControllerModel::JoyConLeft);
  static_assert(advertisedModel(true, "Joy-Con (R)") == ControllerModel::JoyConRight);
  static_assert(!advertisedModel(true, "Joy-Con (r)"));
  static_assert(!advertisedModel(true, "Joy-Con (R) "));
  for (const auto &entry : wireless::catalog::controllers)
    assert(!advertisedModel(false, entry.name));
  assert(advertisedController(true, "Xbox Wireless Controller"));
  assert(!advertisedController(false, "Xbox Wireless Controller"));
  for (auto name : {"Xbox Wireless Headset", "8BitDo Keyboard", "GameSir Mouse", "Wireless Controller",
                    "Xbox Wireless Controller Audio", ""})
    assert(!advertisedController(true, name));
}
