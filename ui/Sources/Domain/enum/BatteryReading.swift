import Foundation

enum BatteryReading {
  static func percent(_ fraction: Float) -> Int? {
    guard fraction.isFinite, (0...1).contains(fraction) else { return nil }
    return Int((fraction * 100).rounded())
  }

  static func level(_ data: Data?) -> Int? {
    guard let data, data.count == 1, let byte = data.first, byte <= 100 else { return nil }
    return Int(byte)
  }
}
