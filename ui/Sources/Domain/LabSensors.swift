import Foundation

struct LabSensors: Equatable {
  var gyro: SIMD3<Double>
  let acceleration: SIMD3<Double>
  let touch: SIMD2<Int>?
  let secondTouch: SIMD2<Int>?
  let battery: Int?

  var hasMotion: Bool { gyro != .zero || acceleration != .zero }

  init(gyro: SIMD3<Double>, acceleration: SIMD3<Double>) {
    self.gyro = gyro
    self.acceleration = acceleration
    touch = nil
    secondTouch = nil
    battery = nil
  }

  init?(_ input: ArraySlice<Int>) {
    let values = Array(input)
    guard [9, 11].contains(values.count),
      values[0...2].allSatisfy({ (-2_300_000...2_300_000).contains($0) }),
      values[3...5].allSatisfy({ (-8000...8000).contains($0) }),
      (values[6] == -1 && values[7] == -1) || values[6...7].allSatisfy({ (0...4095).contains($0) }),
      (-1...100).contains(values[8])
    else { return nil }
    if values.count == 11 {
      guard values[6] >= 0, values[9...10].allSatisfy({ (0...4095).contains($0) }) else {
        return nil
      }
      secondTouch = SIMD2(values[9], values[10])
    } else {
      secondTouch = nil
    }
    gyro = SIMD3(Double(values[0]), Double(values[1]), Double(values[2])) / 1000
    acceleration = SIMD3(Double(values[3]), Double(values[4]), Double(values[5])) / 1000
    touch = values[6] < 0 ? nil : SIMD2(values[6], values[7])
    battery = values[8] < 0 ? nil : values[8]
  }
}

struct Attitude {
  private var rawPitch = 0.0
  private var rawRoll = 0.0
  private var reference = SIMD2<Double>.zero

  var pitch: Double { (rawPitch - reference.x).remainder(dividingBy: 360) }
  var roll: Double { (rawRoll - reference.y).remainder(dividingBy: 360) }

  mutating func recenter() {
    reference = SIMD2(rawPitch, rawRoll)
  }
  private var bias = SIMD3<Double>.zero
  private var initialized = false

  mutating func update(_ reading: LabSensors, micros: Int) {
    let a = reading.acceleration
    let norm = sqrt(a.x * a.x + a.y * a.y + a.z * a.z)
    let stable = (0.85...1.15).contains(norm)
    let dt = Double(micros) / 1_000_000
    let referencePitch = atan2(a.z, hypot(a.x, a.y)) * 180 / Double.pi
    let referenceRoll = atan2(-a.x, a.y) * 180 / Double.pi
    guard initialized, dt > 0, dt <= 0.1 else {
      initialized = stable
      if stable {
        rawPitch = referencePitch
        rawRoll = referenceRoll
      }
      return
    }
    if stable && reading.gyro.absoluteMax < 1.5 {
      bias += (reading.gyro - bias) * (1 - exp(-dt / 3))
    }
    let velocity = reading.gyro - bias
    let blend = stable ? 1 - exp(-dt / 0.5) : 0
    rawPitch += velocity.x * dt
    rawRoll += velocity.z * dt
    rawPitch += (referencePitch - rawPitch).remainder(dividingBy: 360) * blend
    rawRoll += (referenceRoll - rawRoll).remainder(dividingBy: 360) * blend
    rawPitch = rawPitch.remainder(dividingBy: 360)
    rawRoll = rawRoll.remainder(dividingBy: 360)
  }
}

extension SIMD3 where Scalar == Double {
  fileprivate var absoluteMax: Double { Swift.max(abs(x), abs(y), abs(z)) }
}
