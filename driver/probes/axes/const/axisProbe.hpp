#pragma once

namespace axisProbe {
inline constexpr char selectDevice[] = "Set PULSO_USB_ID=VID:PID (hex)\n";
inline constexpr char errorLine[] = "%s\n";
inline constexpr char controllerError[] = "Controller unavailable: %s\n";
inline constexpr char quick[] = "--quick";
inline constexpr char sdlReport[] = "sdl,%lld,%d,%d,%d,%d\n";
inline constexpr char missingTarget[] = "Set PULSO_USB_ID to a configured VID:PID (hex)\n";
inline constexpr char usbInput[] = "usb,%lld,%hd,%hd,%hd,%hd";
inline constexpr char reports[] = "reports=";
inline constexpr char left[] = " left=";
inline constexpr char rightBefore[] = " rightBefore=";
inline constexpr char rightAfter[] = " rightAfter=";
inline constexpr char changed[] = " changed=";
inline constexpr char targetVariable[] = "PULSO_USB_ID";
inline constexpr char usbReport[] = "usb,%lld,%d,%d,%d,%d\n";
inline constexpr char submitTransfer[] = "libusb_submit_transfer";
} // namespace axisProbe
