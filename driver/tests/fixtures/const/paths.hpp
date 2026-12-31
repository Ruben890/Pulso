#pragma once
#include <array>

namespace fixtures::paths {
inline constexpr char sharedProfile[] = "shared/tests/fixtures/preferences.json";
inline constexpr auto profile = std::to_array("/private/tmp/pulso-profile-XXXXXX");
inline constexpr auto catalog = std::to_array("/private/tmp/pulso-catalog-XXXXXX");
inline constexpr auto port = std::to_array("/private/tmp/pulso-port-XXXXXX");
inline constexpr auto preferences = std::to_array("/private/tmp/pulso-paths-XXXXXX");
inline constexpr char support[] = "Library/Application Support/UDC";
inline constexpr char local[] = "Local";
inline constexpr char individual[] = "1-2-41.compensation.json";
inline constexpr char profileFile[] = "1-2-41.json";
inline constexpr char bluetoothFile[] = "Local/1-2-bt-41.json";
inline constexpr char modelFile[] = "1-2.json";
inline constexpr char portFile[] = "1-2-port-123.json";
inline constexpr char localPort[] = "Local/1-2-port-123.json";
inline constexpr char bluetoothPort[] = "Local/1-2-bt-bt-123.json";
} // namespace fixtures::paths
