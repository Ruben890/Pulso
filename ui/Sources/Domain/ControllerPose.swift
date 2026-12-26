import Foundation
import simd

struct ControllerPose {
  private(set) var rotation = simd_quatd(real: 1, imag: .zero)
  private var heading = 0.0

  mutating func advance(rate: SIMD3<Double>, elapsed: Double, tilt: SIMD2<Double>? = nil) {
    let speed = simd_length(rate)
    guard speed.isFinite, elapsed >= 0, elapsed <= 0.1 else {
      self = Self()
      return
    }
    let radians = Double.pi / 180
    if let tilt {
      heading = (heading + rate.y * elapsed).remainder(dividingBy: 360)
      let yaw = simd_quatd(angle: heading * radians, axis: SIMD3(0, 1, 0))
      let pitch = simd_quatd(angle: tilt.x * radians, axis: SIMD3(1, 0, 0))
      let roll = simd_quatd(angle: tilt.y * radians, axis: SIMD3(0, 0, 1))
      rotation = (yaw * pitch * roll).normalized
    } else if speed > 0 {
      let delta = simd_quatd(angle: speed * elapsed * radians, axis: rate / speed)
      rotation = (rotation * delta).normalized
    }
  }

  var plane: (view: Angle, orientation: simd_quatd) {
    let normal = rotation.inverse.act(SIMD3(0, 0, 1))
    if abs(normal.z) < 0.45 {
      if abs(normal.x) > abs(normal.y) {
        let angle = normal.x >= 0 ? Double.pi / 2 : -Double.pi / 2
        return (.side, rotation * simd_quatd(angle: angle, axis: SIMD3(0, 1, 0)))
      }
      let angle = normal.y >= 0 ? -Double.pi / 2 : Double.pi / 2
      return (.top, rotation * simd_quatd(angle: angle, axis: SIMD3(1, 0, 0)))
    }
    if normal.z < 0 {
      return (.back, rotation * simd_quatd(angle: .pi, axis: SIMD3(0, 1, 0)))
    }
    return (.front, rotation)
  }

  var gravity: SIMD3<Double> { rotation.inverse.act(SIMD3(0, 1, 0)) }
}
