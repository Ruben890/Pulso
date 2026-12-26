import Foundation

enum CalibrationSample {
  static func axes(_ line: Substring) -> [Double]? {
    let fields = line.split(separator: " ", maxSplits: 4)
    guard fields.count == 4 else { return nil }
    let values = fields.compactMap { Int16($0).map(Double.init) }
    return values.count == 4 ? values : nil
  }
}
