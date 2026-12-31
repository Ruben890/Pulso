import Foundation

struct AppPreferences {
  static let standard = AppPreferences(defaults: .standard)
  let defaults: UserDefaults

  var temporary: Bool {
    get { defaults.object(forKey: PreferenceKey.temporary) as? Bool ?? true }
    nonmutating set { defaults.set(newValue, forKey: PreferenceKey.temporary) }
  }

  var scan: Bool {
    get { defaults.object(forKey: PreferenceKey.scan) as? Bool ?? true }
    nonmutating set { defaults.set(newValue, forKey: PreferenceKey.scan) }
  }

  var hid: Bool {
    get { defaults.bool(forKey: PreferenceKey.hid) }
    nonmutating set { defaults.set(newValue, forKey: PreferenceKey.hid) }
  }

  var favorites: [String] {
    get { defaults.stringArray(forKey: PreferenceKey.favorites) ?? [] }
    nonmutating set { defaults.set(newValue, forKey: PreferenceKey.favorites) }
  }

  var paired: Bool { defaults.object(forKey: JoyConGrouping.preference) as? Bool ?? true }
  var automaticMotion: Bool { defaults.bool(forKey: PreferenceKey.automaticMotion) }
  var motionPort: Int { defaults.object(forKey: PreferenceKey.motionPort) as? Int ?? 26760 }
  var motionRate: Int { defaults.object(forKey: PreferenceKey.motionRate) as? Int ?? 100 }

  func saveMotion(port: Int, rate: Int) {
    defaults.set(port, forKey: PreferenceKey.motionPort)
    defaults.set(rate, forKey: PreferenceKey.motionRate)
  }

  func beginLoginSetup() -> Bool {
    guard !defaults.bool(forKey: PreferenceKey.loginConfigured) else { return false }
    defaults.set(true, forKey: PreferenceKey.loginConfigured)
    return true
  }
}
