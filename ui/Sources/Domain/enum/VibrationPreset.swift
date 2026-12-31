enum VibrationPreset: String, CaseIterable {
  case soft, balanced, strong, double

  var pattern: VibrationPattern {
    switch self {
    case .soft: return VibrationPattern(low: 15, high: 10, duration: 120)
    case .balanced: return VibrationPattern()
    case .strong: return VibrationPattern(low: 75, high: 60, duration: 350)
    case .double: return VibrationPattern(low: 35, high: 30, duration: 300, repeats: 2)
    }
  }
}
