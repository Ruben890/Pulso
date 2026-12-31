extension Pad {
  func arguments(for reading: Reading) -> [String] {
    if isBluetooth, let connection { return DriverCommand.reading(reading, connection: connection) }
    if reading == .lab, nativeHID == 1, let hapticRegistry, hid?.extendedLab == 1 {
      return DriverCommand.nativeLab(hapticRegistry)
    }
    if reading == .lab, nativeHID == 1 { return DriverCommand.test(id) }
    return DriverCommand.reading(reading, deviceID: id)
  }
}
