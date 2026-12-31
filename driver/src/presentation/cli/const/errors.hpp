#pragma once

namespace pulso::cliErrors {
inline constexpr char benchmarkInputRejected[] = "Benchmark input rejected";
inline constexpr char cannotInspectCurrentExecutable[] = "Cannot inspect current executable";
inline constexpr char cannotReadSignature[] = "Cannot read signature";
inline constexpr char unknownFlag[] = "Unknown flag";
inline constexpr char invalidEffect[] = "Invalid effect";
inline constexpr char physicalHidRegistryIdNotFound[] = "Physical HID registry ID not found";
inline constexpr char invalidMotionSource[] = "Invalid motion source";
inline constexpr char invalidSonyEffect[] = "Invalid Sony effect";
inline constexpr char bluetoothInventoryRequiresJsonIdentified[] =
    "Bluetooth inventory requires --json --identified";
inline constexpr char invalidArguments[] = "Invalid arguments";
} // namespace pulso::cliErrors
