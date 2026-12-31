struct MotionRoute: Equatable {
  var representation = LogicalController.generic
  var triggerStick = false
  var cooldown = 0.1
  var triggerLeft = false
  var triggerRight = false
  var source = MotionMode.automatic
  var plane = RotationPlane.pitchYaw
  var right = true
  var absoluteTilt: Bool?
  var horizontalAxis: TiltAxis?
  var verticalAxis: TiltAxis?
  var invertTiltX: Bool?
  var invertTiltY: Bool?
  var edgeBoost: Bool?
  var sideways: Bool?
  var verticalStart: Bool?
  var tiltLimit: Int?
  var quadratic = false
  var gain = [180.0, 180, 180]
  var deadzone = 0.12
  var smoothing = 0.03
  var gate: UInt64 = 0
  var modifier: UInt64 = 0
  var trigger: UInt64 = 0
  var gesture = MotionGesture.shake
  var intensity = 1.0
  var duration = 0.45
  var cycles = 3.0

  var valid: Bool {
    (5...90).contains(tiltLimit ?? 45) && (0...3).contains(cooldown) && gain.count == 3
      && gain.allSatisfy { (-720...720).contains($0) }
      && (0...0.8).contains(deadzone) && (0...0.5).contains(smoothing)
      && (0.1...4).contains(duration)
      && (0...3).contains(intensity) && (1...12).contains(cycles)
  }
}
