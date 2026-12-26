#include "infrastructure/hid/paired.hpp"
#include <cassert>

void pairedTests() {
  constexpr auto overlap = R"({"SPBluetoothDataType":[{"device_connected":[
 {"Controller":{"device_minorType":"Gamepad","device_address":"01:02:03:04:05:06"}}],
 "device_not_connected":[{"Controller":{"device_minorType":"Gamepad","device_address":"01:02:03:04:05:06"}}]}]})";
  auto all = bluetooth::disconnected(overlap, true);
  assert(json_object_array_length(all.get()) == 1);
  assert(!json_object_get_int(json_object_object_get(json_object_array_get_idx(all.get(), 0), "offline")));
  auto rows = bluetooth::disconnected(R"({"SPBluetoothDataType":[{"device_not_connected":[
 {"Xbox Wireless Controller":{"device_minorType":"Gamepad","device_address":"01:02:03:04:05:06","device_vendorID":"0x045E","device_productID":"0x0B13"}},
 {"Xbox Wireless Controller":{"device_minorType":"Gamepad","device_address":"01:02:03:04:05:07"}},
 {"Alias":{"device_minorType":"Gamepad","device_address":"01-02-03-04-05-06"}},
 {"Xbox Wireless Controller":{"device_minorType":"Headphones","device_address":"01:02:03:04:05:09"}},
 {"DualSense Wireless Controller":{"device_minorType":"Mouse","device_address":"01:02:03:04:05:10"}},
 {"Gamepad":{"device_address":"01:02:03:04:05:11"}},
 {"Keyboard":{"device_minorType":"Keyboard","device_address":"01-02-03-04-05-08"}}
 ]}]})");
  assert(json_object_array_length(rows.get()) == 2);
  auto first = json_object_array_get_idx(rows.get(), 0);
  assert(json_object_get_int(json_object_object_get(first, "vid")) == 1118);
  assert(json_object_get_int(json_object_object_get(first, "pid")) == 2835);
  assert(dump(rows).find("01:02:03") == std::string::npos);
}
