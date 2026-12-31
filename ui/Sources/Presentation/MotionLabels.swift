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
