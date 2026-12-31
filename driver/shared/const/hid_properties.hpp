#pragma once
#include <CoreFoundation/CoreFoundation.h>

namespace hidProperty {
inline constexpr char usbHostDevice[] = "IOUSBHostDevice";
inline const CFStringRef address = CFSTR("DeviceAddress");
inline const CFStringRef sessionID = CFSTR("sessionID");
inline const CFStringRef vendor = CFSTR("idVendor");
inline const CFStringRef productID = CFSTR("idProduct");
inline const CFStringRef usbProduct = CFSTR("USB Product Name");
inline const CFStringRef usbVendor = CFSTR("USB Vendor Name");
inline const CFStringRef usbSerial = CFSTR("USB Serial Number");
inline const CFStringRef location = CFSTR("locationID");
inline const CFStringRef product = CFSTR("Product");
inline const CFStringRef transport = CFSTR("Transport");
inline const CFStringRef serial = CFSTR("SerialNumber");
inline const CFStringRef vendorID = CFSTR("VendorID");
inline const CFStringRef hidProductID = CFSTR("ProductID");
inline const CFStringRef hidLocation = CFSTR("LocationID");
inline const CFStringRef battery = CFSTR("BatteryPercent");
inline const CFStringRef descriptor = CFSTR("ReportDescriptor");
inline const CFStringRef manufacturer = CFSTR("Manufacturer");
inline constexpr char productPrefix[] = "UDC ";
inline constexpr char serialPrefix[] = "UDC-";
inline constexpr char virtualTransport[] = "Virtual";
} // namespace hidProperty
