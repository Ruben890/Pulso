extension DiagnosticReport {
  enum InputProtocol: String, Codable {
    case gip = "GIP"
    case xbox = "Xbox360"
    case gamepad = "HID Gamepad"
    case joystick = "HID Joystick"
    case unknown = "Unknown"
  }
}
