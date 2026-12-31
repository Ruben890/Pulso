struct MotionLabel {
  private init() {}

  static let x = "X"
  static let y = "Y"
  static let axes = [x, y, "Z"]
  static let pitch = "Pitch"
  static let yaw = "Yaw"
  static let roll = "Roll"
  static let combined = "Pitch + Roll"
  static let pitchYaw = "Pitch / Yaw"
  static let pitchRoll = "Pitch / Roll"
  static let yawRoll = "Yaw / Roll"
  static let rotation = [pitch, yaw, roll]
  static let axisTitles = zip(axes, rotation).map { $0 + DisplayFormat.detail + $1 }
  static let imu = "IMU"
  static let dsu = "DSU…"
  static let hertz = "Hz"
  static let angularUnit = "°/s"
  static let gravityUnit = "g"
  static let host = "localhost:"
  static var stick: String { localized(CommonMessage.stickLabel) }

  static func unit(_ angular: Bool) -> String {
    DisplayFormat.detail + (angular ? angularUnit : gravityUnit)
  }

  static func slot(_ index: Int) -> String { localized(CommonMessage.slotNumber, index) }

  static func endpoint(_ port: Int) -> String { "127.0.0.1:\(port)" }

  static func address(_ port: Int, _ index: Int) -> String {
    host + String(port) + DisplayFormat.rateSeparator + slot(index)
  }
}
