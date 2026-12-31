extension Pad {
  var needsGameController: Bool {
    !isBluetooth && !isOffline && nativeHID == 1 && published != 1 && hid?.extendedLab != 1
      && self.protocol == .gamepad && hid?.axes == 0 && hid?.buttons == 0
  }

  var wiredSeries: Bool { !isBluetooth && vid == 0x045e && pid == 0x0b12 }
}
