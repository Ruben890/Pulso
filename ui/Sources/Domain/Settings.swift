import Foundation

struct Settings: Codable, Equatable {
  var buttons = Array(0..<10)
  var percent = [12, 15]
  var measured = false
  var travel: [Int]?
  var triggerCurve: [Int]?

  mutating func assign(_ index: Int, to value: Int) {
    if let previous = buttons.firstIndex(of: value) { buttons.swapAt(index, previous) }
  }

}
