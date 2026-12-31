#pragma once

namespace pulso::usbErrors {
inline constexpr char usbDeviceAwaitingCancelledTransfer[] = "USB device awaiting cancelled transfer";
inline constexpr char usbDeviceTransferCapacityExhausted[] = "USB device transfer capacity exhausted";
inline constexpr char globalUsbTransferCapacityExhausted[] = "Global USB transfer capacity exhausted";
inline constexpr char permissionRequiredUsb[] = "Permission Required (USB)";
inline constexpr char busyUsb[] = "Busy (USB)";
inline constexpr char deviceNotFound[] = "Device not found";
inline constexpr char invalidUsbTransferConfiguration[] = "Invalid USB transfer configuration";
inline constexpr char otherConfigurationActive[] = "Other configuration active";
inline constexpr char nativeDriverActive[] = "Native driver active";
inline constexpr char passiveCaptureOnly[] = "Passive capture only";
inline constexpr char usbAccessBlockedNativeUnknownOrDisabled[] =
    "USB access blocked: native, unknown or disabled profile";
inline constexpr char protocolMismatch[] = "Protocol mismatch";
inline constexpr char virtualPublicationUnavailableOrAlreadyActive[] =
    "Virtual publication unavailable or already active";
inline constexpr char usbSessionChangedBeforeLaunch[] = "USB session changed before launch";
inline constexpr char usbOutputUnavailableOrSaturated[] = "USB output unavailable or saturated";
inline constexpr char usbWriterFailed[] = "USB writer failed";
inline constexpr char noValidInputIn5Seconds[] = "No valid input in 5 seconds";
inline constexpr char unsupportedOrStaleUsbSession[] = "Unsupported or stale USB session";
inline constexpr char noGipInput[] = "No GIP input";
inline constexpr char usbPulseRejected[] = "USB pulse rejected";
inline constexpr char receiverUnavailable[] = "Receiver unavailable";
inline constexpr char receiverInterfaceMismatch[] = "Receiver interface mismatch";
inline constexpr char ledUnavailable[] = "LED unavailable";
inline constexpr char receiverRumbleUnavailable[] = "Receiver rumble unavailable";
inline constexpr char playerDisconnected[] = "Player disconnected";
inline constexpr char noReceiverResponse[] = "No receiver response";
} // namespace pulso::usbErrors
