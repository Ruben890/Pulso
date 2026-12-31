struct GameMotorPower {
  let connection: UInt64
  let percent: Int
  var registration: String? = nil

  static func registry(_ pad: Pad) -> UInt64? {
    guard !pad.isOffline, pad.nativeHID == 1, pad.published != 1, pad.usbMotors == nil,
      !(pad.isBluetooth && pad.editable),
      let token = pad.isBluetooth ? pad.connection : pad.hapticRegistry,
      let id = UInt64(token), id > 0
    else { return nil }
    return id
  }
}
