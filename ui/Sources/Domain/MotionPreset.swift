struct MotionPreset: Identifiable, CaseIterable {
  let id: MotionPresetID
  let settings: MotionRoute

  private init(_ id: MotionPresetID, _ settings: MotionRoute) {
    self.id = id
    self.settings = settings
  }

  static let aim = Self(.aim, MotionRoute(quadratic: true, gain: [70, 70, 90]))
  static let joy = Self(.joy, MotionRoute(representation: .right, source: .hybrid, gesture: .turn))
  static let shake = Self(.shake, MotionRoute(gesture: .shake, cycles: 4))
  static let party = Self(.party, MotionRoute(gesture: .alternate))
  static let sports = Self(.sports, MotionRoute(gesture: .throwing, intensity: 1.5))
  static let tilt = Self(.tilt, MotionRoute(plane: .pitchRoll, gain: [90, 90, 90], gesture: .left))
  static let spin = Self(.spin, MotionRoute(plane: .yawRoll, gesture: .turn))
  static let stick = Self(.stick, MotionRoute(source: .stick))

  static let allCases: [Self] = [.aim, .joy, .shake, .party, .sports, .tilt, .spin, .stick]
}
