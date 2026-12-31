import Foundation

extension GyroCalibration {
  static func key(_ registration: String) -> String { PreferenceKey.gyroBias + registration }

  static func load(_ registration: String, defaults: UserDefaults = .standard) -> SIMD3<Double> {
    guard let values = defaults.array(forKey: key(registration)) as? [Double],
      values.count == 3, values.allSatisfy({ $0.isFinite && abs($0) <= 3 })
    else { return .zero }
    return SIMD3(values)
  }
}
