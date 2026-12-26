enum TriggerPreset: String, CaseIterable {
  case linear = "Lineal"
  case precision = "Precisión"
  case fast = "Rápido"
  case short = "Corto"

  var values: [Int] {
    switch self {
    case .linear: [0, 100, 100]
    case .precision: [3, 100, 35]
    case .fast: [2, 85, 165]
    case .short: [5, 40, 180]
    }
  }
}

enum TriggerCurve {
  static let standard = TriggerPreset.linear.values + TriggerPreset.linear.values

  static func valid(_ values: [Int]) -> Bool {
    (values.count == 6 || (values.count == 7 && (0...40).contains(values[6])))
      && [0, 3].allSatisfy { i in
        (0...25).contains(values[i]) && (35...100).contains(values[i + 1])
          && (0...200).contains(values[i + 2])
      }
  }

  static func output(_ input: Int, index: Int, values: [Int], left: Int = 0) -> Int {
    let margin = index == 1 && values.count == 7 ? left * values[6] / 100 : 0
    let raw = min(input, 2 * max(0, input - margin))
    let base = index * 3
    let t = min(
      1,
      max(
        0,
        (Double(raw) * 100 / 1023 - Double(values[base])) / Double(values[base + 1] - values[base]))
    )
    let factor = Double(values[base + 2] - 100) / 100
    return Int((1023 * (t + factor * t * (1 - t))).rounded())
  }
}
