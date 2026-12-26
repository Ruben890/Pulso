import Foundation

struct Settings: Codable, Equatable {
  var buttons = Array(0..<10)
  var extraButtons: [Int]?
  var percent = [12, 15]
  var measured = false
  var travel: [Int]?
  var vibrationPattern: VibrationPattern?
  var vibrationEnabled: Bool?
  var vibrationStrength: Int?
  var motorPower: Int {
    guard vibrationEnabled != false else { return 0 }
    return vibrationStrength ?? 100
  }

  func motorLevel(_ level: Double) -> Int {
    (Int(level) * motorPower + 50) / 100
  }

  var triggerCurve: [Int]?

  mutating func assign(_ index: Int, to value: Int) {
    if let previous = buttons.firstIndex(of: value) { buttons.swapAt(index, previous) }
  }

}
