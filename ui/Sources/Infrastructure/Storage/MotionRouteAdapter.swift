import Foundation

extension MotionRoute {
  static func key(_ device: String, _ game: String) -> String {
    PreferenceKey.motionRoute + Data(device.utf8).base64EncodedString() + "."
      + Data(game.utf8).base64EncodedString()
  }

  static func remove(_ device: String, defaults: UserDefaults = .standard) {
    let prefix = key(device, "")
    for stored in defaults.dictionaryRepresentation().keys where stored.hasPrefix(prefix) {
      defaults.removeObject(forKey: stored)
    }
  }

  static func load(_ device: String, game: String, defaults: UserDefaults = .standard) -> Self {
    guard
      let data = defaults.data(forKey: key(device, game)) ?? defaults.data(forKey: key(device, "")),
      data.count <= 4096, let route = try? JSONDecoder().decode(Self.self, from: data),
      route.valid
    else { return Self() }
    return route
  }

  func save(_ device: String, game: String, defaults: UserDefaults = .standard) {
    if let data = try? JSONEncoder().encode(self) {
      defaults.set(data, forKey: Self.key(device, game))
    }
  }
}
