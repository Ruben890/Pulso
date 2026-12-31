import Foundation

extension ControllerMembership {
  private static let storageKey = "registeredControllers.v1"

  static func load(from defaults: UserDefaults = .standard) -> Self {
    Self(keys: Set(defaults.stringArray(forKey: storageKey) ?? []))
  }

  mutating func set(_ device: Pad, included: Bool, in defaults: UserDefaults = .standard) {
    update(device, included: included)
    defaults.set(keys.sorted(), forKey: Self.storageKey)
  }
}
