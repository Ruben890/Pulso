#pragma once

namespace compatibilityText {
inline constexpr const char *probes[] = {"gamecontroller", "sdl2", "sdl3"};
inline constexpr char transports[] = "IOHIDManager (all transports)\n";
inline constexpr char missing[] = "Missing probe: ";
inline constexpr char buildProbes[] = " (make probes)\n";
inline constexpr char manual[] =
    "Steam Input, Gamepad API, games and emulators require individual tests (README).\n";
} // namespace compatibilityText
