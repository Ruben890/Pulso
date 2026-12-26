#include "paired.hpp"
#include <CommonCrypto/CommonDigest.h>
#include <algorithm>
#include <array>
#include <charconv>
#include <set>
#include <stdexcept>

namespace bluetooth {
namespace {
std::string_view text(json_object *row, const char *key) {
  auto value = json_object_object_get(row, key);
  if (!json_object_is_type(value, json_type_string))
    return {};
  return {json_object_get_string(value), size_t(json_object_get_string_len(value))};
}

int modelNumber(std::string_view digits) {
  if (!digits.starts_with("0x") || digits.size() > 6)
    return 0;
  unsigned value{};
  auto end = digits.data() + digits.size();
  auto result = std::from_chars(digits.data() + 2, end, value, 16);
  return result.ec == std::errc{} && result.ptr == end ? int(value) : 0;
}

std::string opaqueKey(std::string_view address) {
  if (address.size() != 17)
    return {};
  std::array<unsigned char, 12> bytes{};
  size_t written = 0;
  for (size_t pos = 0; pos < address.size(); ++pos) {
    auto ch = address[pos];
    if (pos % 3 == 2) {
      if (ch != ':' && ch != '-')
        return {};
      continue;
    }
    if (ch >= 'a' && ch <= 'f')
      ch = char(ch - 'a' + 'A');
    if (!(ch >= 'A' && ch <= 'F') && !(ch >= '0' && ch <= '9'))
      return {};
    bytes[written++] = static_cast<unsigned char>(ch);
  }
  std::array<unsigned char, CC_SHA256_DIGEST_LENGTH> digest{};
  CC_SHA256(bytes.data(), CC_LONG(bytes.size()), digest.data());
  return "paired-" + hexBytes(digest.data(), 12);
}
} // namespace

Json disconnected(std::string_view report, bool includeConnected) {
  if (report.empty() || report.size() > 1024 * 1024)
    throw std::runtime_error("Invalid Bluetooth inventory size");
  auto root = own(json_tokener_parse(std::string(report).c_str()));
  auto groups = json_object_object_get(root.get(), "SPBluetoothDataType");
  if (!json_object_is_type(groups, json_type_array))
    throw std::runtime_error("Missing Bluetooth inventory");
  auto result = array();
  std::set<std::string> seen;
  for (size_t i = 0; i < json_object_array_length(groups); i++) {
    auto group = json_object_array_get_idx(groups, i);
    for (bool online : {true, false}) {
      if (online && !includeConnected)
        continue;
      auto devices = json_object_object_get(group, online ? "device_connected" : "device_not_connected");
      if (!json_object_is_type(devices, json_type_array))
        continue;
      for (size_t j = 0; j < json_object_array_length(devices) && seen.size() < 128; ++j) {
        auto entry = json_object_array_get_idx(devices, j);
        if (!json_object_is_type(entry, json_type_object))
          continue;
        json_object_object_foreach(entry, name, device) {
          auto category = text(device, "device_minorType");
          constexpr std::array<std::string_view, 3> categories{"Gamepad", "Joystick", "Game Controller"};
          if (std::find(categories.begin(), categories.end(), category) == categories.end())
            continue;
          auto id = opaqueKey(text(device, "device_address"));
          if (id.empty() || !seen.insert(id).second)
            continue;
          auto row = object();
          put(row, "id", id);
          put(row, "medium", "bluetooth");
          put(row, "offline", online ? 0 : 1);
          put(row, "approved", 0);
          put(row, "vid", modelNumber(text(device, "device_vendorID")));
          put(row, "pid", modelNumber(text(device, "device_productID")));
          put(row, "product", std::string(name));
          put(row, "protocol", "Paired");
          append(result, row);
        }
      }
    }
  }
  return result;
}
} // namespace bluetooth
