enum TiltAxis: UInt8, Codable, CaseIterable {
  case automatic, pitch, yaw, roll, pitchRoll

  var title: String {
    switch self {
    case .automatic: return "Automática"
    case .pitch: return "Pitch"
    case .yaw: return "Yaw"
    case .roll: return "Roll"
    case .pitchRoll: return "Pitch + Roll"
    }
  }
}

extension MotionRoute {
  mutating func copyGesture(from other: MotionRoute) {
    gesture = other.gesture
    trigger = other.trigger
    triggerLeft = other.triggerLeft
    triggerRight = other.triggerRight
    triggerStick = other.triggerStick
    duration = other.duration
    cycles = other.cycles
    intensity = other.intensity
    cooldown = other.cooldown
  }
}
