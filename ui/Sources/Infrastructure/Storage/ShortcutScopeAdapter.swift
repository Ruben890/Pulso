import Foundation

extension ShortcutScope {
  static func preference(_ pad: Pad) -> String {
    PreferenceKey.backgroundShortcuts + pad.sharedKey
  }

  static func load(_ pad: Pad, from defaults: UserDefaults = .standard) -> Self {
    let key = preference(pad)
    return Self(
      enabled: defaults.bool(forKey: key),
      application: defaults.string(forKey: key + PreferenceKey.shortcutAppSuffix) ?? "")
  }
}
