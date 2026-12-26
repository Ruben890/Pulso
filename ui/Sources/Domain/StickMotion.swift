import Foundation

struct StickMotion: Codable, Equatable {
  enum Side: Int, Codable { case left, right }
  var stick = Side.right
  var sensitivity = 180.0
  var verticalSensitivity: Double?
  var deadzone = 0.12
  var invertX = false
  var invertY = false
  var activation = 0

  var gameOutput: Bool?
  var quadratic: Bool?
  var toggle: Bool?
  var smoothOutput: Bool?
  var consumeStick: Bool?

  static func key(_ registration: String, game: String) -> String {
    "stickMotion." + registration + "." + Data(game.utf8).base64EncodedString()
  }

  var valid: Bool {
    (1...720).contains(verticalSensitivity ?? sensitivity) && (0...0.8).contains(deadzone)
      && (1...720).contains(sensitivity)
  }

  func record(connection: UInt64) -> String {
    guard valid, gameOutput == true, (0...1023).contains(activation),
      toggle != true || activation != 0
    else { return "" }
    var flags = invertX ? 1 : 0
    if invertY { flags |= 2 }
    if quadratic == true { flags |= 4 }
    if toggle == true { flags |= 8 }
    if verticalSensitivity != nil { flags |= 16 }
    if smoothOutput == true { flags |= 32 }
    if consumeStick == true { flags |= 64 }
    var fields = [
      stick.rawValue, Int(sensitivity.rounded()), Int((deadzone * 100).rounded()), flags,
      activation,
    ]
    if let verticalSensitivity { fields.append(Int(verticalSensitivity.rounded())) }
    return String(connection) + "," + fields.map(String.init).joined(separator: ",") + ";"
  }

  func velocity(_ sample: LabSample, enabled: Bool) -> SIMD2<Double> {
    guard enabled, sample.buttons & activation == activation,
      valid
    else { return .zero }
    let offset = stick == .left ? 0 : 2
    let x = Double(sample.raw[offset]) / 32768
    let y = Double(sample.raw[offset + 1]) / 32768
    let distance = hypot(x, y)
    guard distance > deadzone else { return .zero }
    var fraction = (min(distance, 1) - deadzone) / (1 - deadzone)
    if quadratic == true { fraction *= fraction }
    let factor = fraction / distance
    return SIMD2(invertX ? -x : x, invertY ? -y : y)
      * SIMD2(sensitivity, verticalSensitivity ?? sensitivity) * factor
  }
}
