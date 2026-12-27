import Combine
import Foundation

final class SensorPreview: ObservableObject {
  private let handle = pulso_preview_create()
  private(set) var pose = ControllerPose()
  private var previous: UInt64?
  private(set) var physical = false
  private(set) var reading: LabSensors?
  private(set) var pitch = 0.0
  private(set) var roll = 0.0
  @Published private(set) var trace = MotionTrace()

  deinit { pulso_preview_free(handle) }

  func reset() {
    pulso_preview_center(handle)
    pose = ControllerPose()
    previous = nil
    reading = nil
    pitch = 0
    roll = 0
    trace = MotionTrace()
  }

  func gesture(_ gesture: MotionGesture, route: MotionRoute) {
    var profile = route.bridgeProfile
    profile.gesture = gesture.rawValue
    pulso_preview_gesture(handle, profile)
  }

  func update(_ sample: LabSample, route: MotionRoute) {
    let useSensor =
      (route.source == .automatic || route.source == .physical) && sample.sensors?.hasMotion == true
    if physical != useSensor {
      reset()
      physical = useSensor
    }
    if route.source == .physical && !useSensor {
      if reading != nil { reset() }
      return
    }
    let now = DispatchTime.now().uptimeNanoseconds
    let elapsed = Double(now - (previous ?? now)) / 1e9
    previous = now
    if !useSensor && elapsed == 0 && route.verticalStart == true {
      pose.advance(rate: .zero, elapsed: 0, tilt: SIMD2(90, 0))
    }
    if useSensor {
      reading = sample.sensors
      pitch = sample.pitch
      roll = sample.roll
    } else {
      guard handle != nil, sample.raw.count >= 4 else { return }
      var input = PulsoInput()
      input.lx = Int16(clamping: sample.raw[0])
      input.ly = Int16(clamping: sample.raw[1])
      input.rx = Int16(clamping: sample.raw[2])
      input.ry = Int16(clamping: sample.raw[3])
      input.buttons = UInt64(bitPattern: Int64(sample.buttons))
      if route.source == .hybrid, let sensor = sample.sensors, sensor.hasMotion {
        input.physical = 1
        input.gx = sensor.gyro.x
        input.gy = sensor.gyro.y
        input.gz = sensor.gyro.z
        input.ax = sensor.acceleration.x
        input.ay = sensor.acceleration.y
        input.az = sensor.acceleration.z
      }
      let output = pulso_preview_step(handle, route.bridgeProfile, input, elapsed)
      let gravity = SIMD3(output.ax, output.ay, output.az)
      reading = LabSensors(gyro: SIMD3(output.gx, output.gy, output.gz), acceleration: gravity)
      pitch = atan2(-gravity.z, hypot(gravity.x, gravity.y)) * 180 / .pi
      roll = atan2(gravity.x, gravity.y) * 180 / .pi
    }
    if let reading {
      pose.advance(rate: reading.gyro, elapsed: elapsed, tilt: physical ? SIMD2(pitch, roll) : nil)
      trace.append(
        .init(milliseconds: now / 1_000_000, gyro: reading.gyro, acceleration: reading.acceleration)
      )
    }
  }
}
