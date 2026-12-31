struct DeviceNotification {
  private init() {}

  static let serviceClasses = ["IOUSBHostDevice", "IOHIDDevice"]
  static let device = "device"
  static let charge = "charge."
  static let pad = "pad."
}
