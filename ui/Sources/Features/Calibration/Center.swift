import Foundation

extension Settings {
  mutating func center(_ data: Data) throws {
    let samples = String(decoding: data, as: UTF8.self).split(separator: "\n").map {
      $0.split(separator: " ").compactMap { Double($0) }
    }.filter { $0.count == 4 }
    guard samples.count >= 30 else { throw CocoaError(.fileReadCorruptFile) }
    var zones = [Int]()
    for i in [0, 2] {
      let peak = samples.map { hypot($0[i], $0[i + 1]) }.max() ?? 0
      guard peak < 8192 else { throw CocoaError(.fileReadCorruptFile) }
      zones.append(max(4, Int(ceil(peak / 327.68)) + 3))
    }
    percent = zones
    measured = true
  }
}
