#pragma once

namespace pulso::hidErrors {
inline constexpr char invalidBluetoothInventorySize[] = "Invalid Bluetooth inventory size";
inline constexpr char missingBluetoothInventory[] = "Missing Bluetooth inventory";
inline constexpr char invalidRegistry[] = "Invalid registry";
inline constexpr char hapticSessionUnavailable[] = "Haptic session unavailable";
inline constexpr char unsupportedHidLayout[] = "Unsupported HID layout";
inline constexpr char invalidHidButtonCount[] = "Invalid HID button count";
inline constexpr char hidCreationReturnedNoDevice[] = "HID creation returned no device";
inline constexpr char hidProperty[] = "HID property";
inline constexpr char hidReportFailed[] = "HID report failed ";
inline constexpr char unsupportedBluetoothOutput[] = "Unsupported Bluetooth output";
inline constexpr char unableToOpenBluetoothController[] = "Unable to open Bluetooth controller";
inline constexpr char bluetoothPulseOrStopRejected[] = "Bluetooth pulse or stop rejected";
inline constexpr char hidOpenFailedCheckAccessOrBusy[] = "HID open failed: check access or busy device";
inline constexpr char hidMonitorError[] = "HID monitor error";
inline constexpr char noNativeHidInputObserved[] = "No native HID input observed";
inline constexpr char iohidmanagerUnavailable[] = "IOHIDManager unavailable";
inline constexpr char noSonyDescriptor[] = "No Sony descriptor";
inline constexpr char invalidSonyLayout[] = "Invalid Sony layout";
inline constexpr char unknownSonyLayout[] = "Unknown Sony layout";
inline constexpr char sonyControllerUnavailable[] = "Sony controller unavailable";
inline constexpr char sonyOutputRejected[] = "Sony output rejected";
inline constexpr char joyConNotAvailableForThisSide[] = "Joy-Con not available for this side";
inline constexpr char twoDistinctJoyConIdsRequired[] = "Two distinct Joy-Con IDs required";
inline constexpr char joyConInputIncompleteOrDisconnected[] = "Joy-Con input incomplete or disconnected";
inline constexpr char missingControllerIdentity[] = "Missing controller identity";
inline constexpr char unsupportedNintendoController[] = "Unsupported Nintendo controller";
inline constexpr char missingHidDescriptor[] = "Missing HID descriptor";
inline constexpr char unsupportedNintendoCommandLayout[] = "Unsupported Nintendo command layout";
inline constexpr char cannotOpenNintendoController[] = "Cannot open Nintendo controller";
inline constexpr char nintendoControllerDisconnected[] = "Nintendo controller disconnected";
inline constexpr char nintendoCommandRejected[] = "Nintendo command rejected";
inline constexpr char nintendoCommandNotAcknowledged[] = "Nintendo command not acknowledged";
inline constexpr char cannotOpenBluetoothInventory[] = "Cannot open Bluetooth inventory";
inline constexpr char bluetoothInventoryUnavailable[] = "Bluetooth inventory unavailable";
inline constexpr char alreadyPublishing[] = "Already publishing";
inline constexpr char missingFactory[] = "Missing HID factory";
inline constexpr char inactivePublisher[] = "Inactive HID publisher";
inline constexpr char deviceCreation[] =
    "IOHIDUserDevice creation failed. Check com.apple.developer.hid.virtual.device entitlement";
} // namespace pulso::hidErrors
