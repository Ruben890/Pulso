import Foundation

struct StickMotion: Codable, Equatable {
  enum Side: Int, Codable { case left, right }
  var stick = Side.right
  var sensitivity = 180.0
  var deadzone = 0.12
  var invertX = false
  var invertY = false
  var activation = 0

  func velocity(_ sample: LabSample, enabled: Bool) -> SIMD2<Double> {
    guard enabled, sample.buttons & activation == activation,
      (0...0.8).contains(deadzone), (1...720).contains(sensitivity)
    else { return .zero }
    let offset = stick == .left ? 0 : 2
    let x = Double(sample.raw[offset]) / 32768
    let y = Double(sample.raw[offset + 1]) / 32768
    let distance = hypot(x, y)
    guard distance > deadzone else { return .zero }
    let factor = (min(distance, 1) - deadzone) / (1 - deadzone) * sensitivity / distance
    return SIMD2(invertX ? -x : x, invertY ? -y : y) * factor
  }
}
