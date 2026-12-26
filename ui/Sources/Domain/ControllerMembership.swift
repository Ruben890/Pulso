import Foundation

struct ControllerMembership {
  private static let storageKey = "registeredControllers.v1"
  private var keys: Set<String>

  static func load(from defaults: UserDefaults = .standard) -> Self {
    Self(keys: Set(defaults.stringArray(forKey: storageKey) ?? []))
  }

  func wirelessKeys(for pad: Pad) -> [String] {
    keys.filter(pad.acceptsWirelessKey).sorted()
  }

  func contains(_ device: Pad) -> Bool {
    keys.contains(device.registrationKey)
  }

  func sharesModel(_ device: Pad) -> Bool {
    let prefix = "\(device.vid)-\(device.pid)-"
    return keys.contains { $0 != device.registrationKey && $0.hasPrefix(prefix) }
  }

  func canDelete(_ device: Pad) -> Bool {
    contains(device) && (!(device.serial ?? "").isEmpty || !sharesModel(device))
  }

  mutating func set(_ device: Pad, included: Bool, in defaults: UserDefaults = .standard) {
    if included { keys.insert(device.registrationKey) } else { keys.remove(device.registrationKey) }
    defaults.set(keys.sorted(), forKey: Self.storageKey)
  }
}
