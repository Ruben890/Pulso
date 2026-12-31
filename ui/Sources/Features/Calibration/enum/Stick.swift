enum Stick: Int, CaseIterable {
  case left = 0
  case right = 1

  var name: String {
    self == .left
      ? localized(CalibrationMessage.leftStick) : localized(CalibrationMessage.rightStick)
  }
}
