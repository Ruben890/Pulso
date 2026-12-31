extension LogicalController {
  private static let labelPrefix = "ui.logicalController."
  var title: String { localized(Self.labelPrefix + rawValue) }
}

extension MotionPreset {
  private static let labelPrefix = "ui.motionPreset."
  var title: String { localized(Self.labelPrefix + id.rawValue) }
}

extension TiltResponse {
  private static let labelPrefix = "ui.tiltResponse."
  var title: String { localized(Self.labelPrefix + rawValue) }
}

extension TiltOrientation {
  private static let labelPrefix = "ui.tiltOrientation."
  var title: String { localized(Self.labelPrefix + rawValue) }
}

extension MotionStyle {
  private static let labelPrefix = "ui.motionStyle."
  var title: String { localized(Self.labelPrefix + rawValue) }
}

extension TriggerPreset {
  private static let labelPrefix = "ui.triggerPreset."
  var title: String { localized(Self.labelPrefix + rawValue) }
}

struct GestureLabel {
  let gesture: MotionGesture
  let key: String

  static let options: [GestureLabel] = [
    .init(gesture: .none, key: MotionMessage.none.rawValue),
    .init(gesture: .shake, key: CommonMessage.shake.rawValue),
    .init(gesture: .forward, key: MotionMessage.forward.rawValue),
    .init(gesture: .back, key: MotionMessage.back.rawValue),
    .init(gesture: .left, key: MotionMessage.left.rawValue),
    .init(gesture: .right, key: MotionMessage.right.rawValue),
    .init(gesture: .turn, key: CommonMessage.turn.rawValue),
    .init(gesture: .pitch, key: MotionMessage.verticalTurn.rawValue),
    .init(gesture: .roll, key: MotionMessage.sideRoll.rawValue),
    .init(gesture: .up, key: MotionMessage.up.rawValue),
    .init(gesture: .down, key: MotionMessage.down.rawValue),
    .init(gesture: .circle, key: CommonMessage.circle.rawValue),
    .init(gesture: .oscillate, key: CommonMessage.swing.rawValue),
    .init(gesture: .throwing, key: CommonMessage.throwLabel.rawValue),
    .init(gesture: .alternate, key: MotionMessage.alternate.rawValue),
    .init(gesture: .center, key: CommonMessage.recenter.rawValue),
  ]
}
