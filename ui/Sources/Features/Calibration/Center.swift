import Foundation

enum CenterFailure: Error { case insufficient, unstable }

extension Settings {
  mutating func center(_ data: Data) throws {
    let samples = String(decoding: data, as: UTF8.self).split(separator: "\n").map {
      $0.split(separator: " ").compactMap { Int16($0).map(Double.init) }
    }.filter { $0.count == 4 }
    // Quiet controllers send only changes. Both readers sample for up to five seconds.
    guard samples.count >= 5 else { throw CenterFailure.insufficient }
    var zones = [Int]()
    for i in [0, 2] {
      let peak = samples.map { hypot($0[i], $0[i + 1]) }.max() ?? 0
      guard peak < 8192 else { throw CenterFailure.unstable }
      for axis in i...(i + 1) {
        let values = samples.map { $0[axis] }
        guard let low = values.min(), let high = values.max(), high - low <= 3277 else {
          throw CenterFailure.unstable
        }
      }
      zones.append(max(4, Int(ceil(peak / 327.68)) + 3))
    }
    percent = zones
    measured = true
  }
}
