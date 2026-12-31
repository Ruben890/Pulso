struct GyroCalibration {
  private var sum = SIMD3<Double>.zero
  private var count = 0
  private var elapsed = 0
  private var gravity: SIMD3<Double>?

  mutating func record(_ reading: LabSensors, micros: Int) -> Result {
    let a = reading.acceleration
    let g = reading.gyro
    let delta = a - (gravity ?? a)
    guard (1...100_000).contains(micros), (0.90...1.10).contains((a * a).sum()),
      (delta * delta).sum() < 0.0025, (g * g).sum() < 9
    else { return .rejected }
    if count > 0 {
      let drift = g - sum / Double(count)
      guard (drift * drift).sum() < 1 else { return .rejected }
    }
    gravity = gravity ?? a
    count += 1
    elapsed += micros
    sum += g
    guard elapsed >= 2_000_000 else { return .collecting }
    guard count >= 40 else { return .rejected }
    return .measured(sum / Double(count))
  }
}
