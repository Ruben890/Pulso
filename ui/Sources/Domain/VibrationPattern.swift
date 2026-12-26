import Foundation

enum VibrationPreset: String, CaseIterable {
  case soft, balanced, strong, double

  var title: String {
    switch self {
    case .soft: return localized("Suave")
    case .balanced: return localized("Equilibrado")
    case .strong: return localized("Intenso")
    case .double: return localized("Doble pulso")
    }
  }

  var pattern: VibrationPattern {
    switch self {
    case .soft: return VibrationPattern(low: 15, high: 10, duration: 120)
    case .balanced: return VibrationPattern()
    case .strong: return VibrationPattern(low: 75, high: 60, duration: 350)
    case .double: return VibrationPattern(low: 35, high: 30, duration: 300, repeats: 2)
    }
  }
}

struct VibrationPattern: Codable, Equatable {
  var low = 25
  var high = 20
  var duration = 150
  var repeats = 1

  var valid: Bool {
    [low, high].allSatisfy { (0...100).contains($0) }
      && (50...1000).contains(duration) && (1...3).contains(repeats)
  }

  var elapsed: Int { duration * repeats + 100 * (repeats - 1) }

  func levels(_ settings: Settings, capabilities: Int) -> [Int] {
    guard capabilities & 1 != 0 else { return [0, 0, 0, 0] }
    // The helper expects four channels. Laboratory previews drive only the body motors.
    return [settings.motorLevel(Double(low)), settings.motorLevel(Double(high)), 0, 0]
  }
}
