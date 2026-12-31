extension TiltAxis: Codable {}

extension MotionMode: Codable {}

extension RotationPlane: Codable {}

extension MotionGesture: Codable {}

private struct MotionRouteDTO: Codable {
  let representation: LogicalController
  let triggerStick: Bool
  let cooldown: Double
  let triggerLeft: Bool
  let triggerRight: Bool
  let source: MotionMode
  let plane: RotationPlane
  let right: Bool
  let absoluteTilt: Bool?
  let horizontalAxis: TiltAxis?
  let verticalAxis: TiltAxis?
  let invertTiltX: Bool?
  let invertTiltY: Bool?
  let edgeBoost: Bool?
  let sideways: Bool?
  let verticalStart: Bool?
  let tiltLimit: Int?
  let quadratic: Bool
  let gain: [Double]
  let deadzone: Double
  let smoothing: Double
  let gate: UInt64
  let modifier: UInt64
  let trigger: UInt64
  let gesture: MotionGesture
  let intensity: Double
  let duration: Double
  let cycles: Double
}

extension MotionRoute: Codable {
  init(from decoder: Decoder) throws {
    let dto = try MotionRouteDTO(from: decoder)
    self.init(
      representation: dto.representation,
      triggerStick: dto.triggerStick,
      cooldown: dto.cooldown,
      triggerLeft: dto.triggerLeft,
      triggerRight: dto.triggerRight,
      source: dto.source,
      plane: dto.plane,
      right: dto.right,
      absoluteTilt: dto.absoluteTilt,
      horizontalAxis: dto.horizontalAxis,
      verticalAxis: dto.verticalAxis,
      invertTiltX: dto.invertTiltX,
      invertTiltY: dto.invertTiltY,
      edgeBoost: dto.edgeBoost,
      sideways: dto.sideways,
      verticalStart: dto.verticalStart,
      tiltLimit: dto.tiltLimit,
      quadratic: dto.quadratic,
      gain: dto.gain,
      deadzone: dto.deadzone,
      smoothing: dto.smoothing,
      gate: dto.gate,
      modifier: dto.modifier,
      trigger: dto.trigger,
      gesture: dto.gesture,
      intensity: dto.intensity,
      duration: dto.duration,
      cycles: dto.cycles)
  }

  func encode(to encoder: Encoder) throws {
    let dto = MotionRouteDTO(
      representation: self.representation,
      triggerStick: self.triggerStick,
      cooldown: self.cooldown,
      triggerLeft: self.triggerLeft,
      triggerRight: self.triggerRight,
      source: self.source,
      plane: self.plane,
      right: self.right,
      absoluteTilt: self.absoluteTilt,
      horizontalAxis: self.horizontalAxis,
      verticalAxis: self.verticalAxis,
      invertTiltX: self.invertTiltX,
      invertTiltY: self.invertTiltY,
      edgeBoost: self.edgeBoost,
      sideways: self.sideways,
      verticalStart: self.verticalStart,
      tiltLimit: self.tiltLimit,
      quadratic: self.quadratic,
      gain: self.gain,
      deadzone: self.deadzone,
      smoothing: self.smoothing,
      gate: self.gate,
      modifier: self.modifier,
      trigger: self.trigger,
      gesture: self.gesture,
      intensity: self.intensity,
      duration: self.duration,
      cycles: self.cycles)
    try dto.encode(to: encoder)
  }
}
