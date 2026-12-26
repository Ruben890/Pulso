extension Settings {
  static func observedExtraButtons(_ mask: Int) -> [Int] {
    (10..<64).filter { mask & (1 << $0) != 0 }
  }

  mutating func swapExtraButtons(_ source: Int, _ other: Int, observed: Int) {
    let available = Self.observedExtraButtons(observed)
    guard available.contains(source), available.contains(other), source != other else { return }
    let standard = Array(10..<64)
    var values = extraButtons ?? standard
    guard values.sorted() == standard else { return }
    values.swapAt(source - 10, other - 10)
    extraButtons = values == standard ? nil : values
  }
}
