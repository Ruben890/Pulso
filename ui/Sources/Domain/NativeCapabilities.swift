struct NativeCapabilities: Equatable {
  let buttons: Int?
  let axes: Int?
  let hat: Int?
  let transport: String?
  let batteryPercent: Int?
  var extendedLab: Int? = nil
  var pulseAvailable: Int? = nil
}

extension Pad {
  var batteryLevel: Int? {
    guard let level = hid?.batteryPercent, (0...100).contains(level) else { return nil }
    return level
  }
}
