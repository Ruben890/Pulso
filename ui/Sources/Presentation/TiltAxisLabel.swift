extension TiltAxis {
  var title: String {
    switch self {
    case .automatic: return CommonMessage.automatic.rawValue
    case .pitch: return MotionLabel.pitch
    case .yaw: return MotionLabel.yaw
    case .roll: return MotionLabel.roll
    case .pitchRoll: return MotionLabel.combined
    }
  }
}
