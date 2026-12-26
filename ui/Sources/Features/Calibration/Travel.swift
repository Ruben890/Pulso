import Foundation

enum Stick: Int, CaseIterable {
  case left, right
  var name: String { self == .left ? localized("izquierdo") : localized("derecho") }
}

enum CalibrationError: Error { case incomplete, wrongStick }

extension Settings {
  mutating func applyCircle(_ data: Data, stick: Stick) throws {
    let index = stick.rawValue * 2
    let other = 2 - index
    var limits = [Double](repeating: 0, count: 4)
    var sectors = Set<Int>()
    var moving = 0
    var simultaneous = 0
    for line in String(decoding: data, as: UTF8.self).split(separator: "\n") {
      guard let axes = CalibrationSample.axes(line) else { continue }
      let x = axes[index]
      let y = axes[index + 1]
      guard hypot(x, y) > 21000 else { continue }
      moving += 1
      if hypot(axes[other], axes[other + 1]) > 18500 { simultaneous += 1 }
      let angle = atan2(y, x) + Double.pi
      sectors.insert(Int(angle * 12 / (2 * Double.pi)) % 12)
      for (i, value) in [-x, x, -y, y].enumerated() { limits[i] = max(limits[i], value) }
    }
    guard moving >= 30, sectors.count == 12, limits.allSatisfy({ $0 >= 21299 }) else {
      throw CalibrationError.incomplete
    }
    guard simultaneous * 10 < moving else { throw CalibrationError.wrongStick }
    var result = travel ?? Array(repeating: 100, count: 8)
    guard result.count == 8 else { throw CalibrationError.incomplete }
    for i in 0..<4 { result[index * 2 + i] = min(100, Int(ceil(limits[i] / 327.68))) }
    travel = result
    measured = true
  }
}
