import Combine
import Foundation

final class SensorPreview: ObservableObject {
  private let handle = pulso_preview_create()
  private var previous: UInt64?
  private(set) var physical = false
  private(set) var reading: LabSensors?
  private(set) var pitch = 0.0
  private(set) var roll = 0.0
  @Published private(set) var trace = MotionTrace()

  deinit { pulso_preview_free(handle) }

  func reset() {
    pulso_preview_center(handle)
    previous = nil
    reading = nil
    pitch = 0
    roll = 0
    trace = MotionTrace()
  }

  func update(_ sample: LabSample, route: MotionRoute, automatic: Bool) {
    let useSensor = automatic && sample.sensors?.hasMotion == true
    if physical != useSensor {
      reset()
      physical = useSensor
    }
    let now = DispatchTime.now().uptimeNanoseconds
    let elapsed = Double(now - (previous ?? now)) / 1e9
    previous = now
    if useSensor {
      reading = sample.sensors
      pitch = sample.pitch
      roll = sample.roll
    } else {
      guard handle != nil, sample.axes.count >= 4 else { return }
      var input = PulsoInput()
      input.lx = Int16(clamping: sample.axes[0])
      input.ly = Int16(clamping: sample.axes[1])
      input.rx = Int16(clamping: sample.axes[2])
      input.ry = Int16(clamping: sample.axes[3])
      input.buttons = UInt64(bitPattern: Int64(sample.buttons))
      let output = pulso_preview_step(handle, route.bridgeProfile, input, elapsed)
      let gravity = SIMD3(output.ax, output.ay, output.az)
      reading = LabSensors(gyro: SIMD3(output.gx, output.gy, output.gz), acceleration: gravity)
      pitch = atan2(-gravity.z, hypot(gravity.x, gravity.y)) * 180 / .pi
      roll = atan2(gravity.x, gravity.y) * 180 / .pi
    }
    if let reading {
      trace.append(
        .init(milliseconds: now / 1_000_000, gyro: reading.gyro, acceleration: reading.acceleration)
      )
    }
  }
}
