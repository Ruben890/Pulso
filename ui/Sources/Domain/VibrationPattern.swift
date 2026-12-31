struct VibrationPattern: Equatable {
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
