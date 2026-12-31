enum TriggerPreset: String, CaseIterable {
  case linear
  case precision
  case fast
  case short

  var values: [Int] {
    switch self {
    case .linear: [0, 100, 100]
    case .precision: [3, 100, 35]
    case .fast: [2, 85, 165]
    case .short: [5, 40, 180]
    }
  }
}
