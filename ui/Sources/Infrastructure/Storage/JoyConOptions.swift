extension JoyConGrouping {
  static let preference = PreferenceKey.joyConPair
  static let combine = DriverEnvironment.joyConCombine
  static let driver = DriverEnvironment.joyConDriver

  static func options(_ pads: [Pad], paired: Bool) -> [String: String] {
    guard available(pads) else { return [:] }
    return [
      driver: DriverProtocol.enabled,
      combine: paired ? DriverProtocol.enabled : DriverProtocol.disabled,
    ]
  }
}
