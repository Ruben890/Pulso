import Foundation

struct ControllerMembership {
  private static let storageKey = "registeredControllers.v1"
  private var keys: Set<String>

  static func load(from defaults: UserDefaults = .standard) -> Self {
    Self(keys: Set(defaults.stringArray(forKey: storageKey) ?? []))
  }

  func contains(_ device: Pad) -> Bool {
    keys.contains(device.registrationKey)
  }

  mutating func set(_ device: Pad, included: Bool, in defaults: UserDefaults = .standard) {
    if included { keys.insert(device.registrationKey) } else { keys.remove(device.registrationKey) }
    defaults.set(keys.sorted(), forKey: Self.storageKey)
  }
}
