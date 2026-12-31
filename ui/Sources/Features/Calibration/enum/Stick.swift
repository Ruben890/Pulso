enum Stick: Int, CaseIterable {
  case left, right
  var name: String {
    self == .left
      ? localized(CalibrationMessage.leftStick) : localized(CalibrationMessage.rightStick)
  }
}
