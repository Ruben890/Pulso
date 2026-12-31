import Foundation
import simd

// Coordinates follow LabSensors, with gravity along +Y at rest.
private struct ReferenceIMU {
  private var q = simd_quatd(real: 1, imag: .zero)
  private var integral = SIMD3<Double>.zero

  private var gravity: SIMD3<Double> { q.act([0, 1, 0]) }

  var pitch: Double {
    atan2(gravity.z, hypot(gravity.x, gravity.y)) * 180 / .pi
  }

  mutating func mahony(_ sample: LabSensors, dt: Double) {
    var rate = sample.gyro * (Double.pi / 180)
    if (0.85...1.15).contains(length(sample.acceleration)) {
      let error = cross(gravity, normalize(sample.acceleration))
      integral += error * (0.1 * dt)
      rate += 2 * error
    }
    integrate(rate + integral, correction: .zero, dt: dt)
  }

  mutating func madgwick(_ sample: LabSensors, dt: Double) {
    var correction = SIMD4<Double>.zero
    if (0.85...1.15).contains(length(sample.acceleration)) {
      let e = gravity - normalize(sample.acceleration)
      let x = q.imag.x
      let y = q.imag.y
      let z = q.imag.z
      let w = q.real
      // Transpose of the gravity Jacobian times the three residuals, in xyzw order.
      let gradient = SIMD4(
        y * e.x - 2 * x * e.y + w * e.z,
        x * e.x + z * e.z,
        -w * e.x - 2 * z * e.y + y * e.z,
        -z * e.x + x * e.z)
      if length(gradient) > 1e-12 { correction = 0.04 * normalize(gradient) }
    }
    integrate(sample.gyro * (Double.pi / 180), correction: correction, dt: dt)
  }

  private mutating func integrate(_ rate: SIMD3<Double>, correction: SIMD4<Double>, dt: Double) {
    let derivative = (simd_quatd(real: 0, imag: rate) * q).vector * 0.5
    q = simd_quatd(vector: normalize(q.vector + (derivative - correction) * dt))
  }
}

@main
enum MotionComparison {
  static func main() {
    for hz in [100, 250] {
      for bias in [0.0, 0.8] {
        compare(hz: hz, bias: bias)
      }
    }
  }

  private static func compare(hz: Int, bias: Double) {
    var current = Attitude()
    var mahony = ReferenceIMU()
    var madgwick = ReferenceIMU()
    var squared = SIMD3<Double>.zero
    let dt = 1 / Double(hz)
    var previous = 0.0
    for index in 0..<(30 * hz) {
      let t = Double(index) * dt
      let target = (5..<25).contains(t) ? 35 * sin(Double.pi * t) : 0
      let radians = target * Double.pi / 180
      let scale = (12..<13).contains(t) ? 1600.0 : 1000.0
      let rate = (target - previous) / dt + bias + 0.3 * sin(37 * t)
      let z = scale * sin(radians) + 6 * sin(51 * t)
      let input = [Int(rate * 1000), 0, 0, 0, Int(scale * cos(radians)), Int(z), -1, -1, -1]
      guard let sample = LabSensors(input[...]) else { fatalError("invalid fixture") }
      let resumed = index == 4 * hz
      if resumed {
        mahony = ReferenceIMU()
        madgwick = ReferenceIMU()
      }
      current.update(sample, micros: resumed ? 300_000 : 1_000_000 / hz)
      mahony.mahony(sample, dt: dt)
      madgwick.madgwick(sample, dt: dt)
      let error = SIMD3(current.pitch, mahony.pitch, madgwick.pitch) - target
      squared += error * error
      previous = target
    }
    let rms = (squared / Double(30 * hz)).squareRoot()
    print("Hz", hz, "bias", bias, "RMS degrees (Pulso, Mahony, Madgwick)", rms)
    precondition(rms.x < 0.5 && rms.y < 1 && rms.z < 1)
  }
}
