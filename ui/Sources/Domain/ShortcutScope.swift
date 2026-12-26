import Foundation

struct ShortcutScope: Equatable {
  let enabled: Bool
  let application: String

  static func preference(_ pad: Pad) -> String {
    "shortcuts.background." + pad.sharedKey
  }

  static func load(_ pad: Pad, from defaults: UserDefaults = .standard) -> Self {
    let key = preference(pad)
    return Self(
      enabled: defaults.bool(forKey: key), application: defaults.string(forKey: key + ".app") ?? "")
  }

  func permits(front: String?, favorites: [String]) -> Bool {
    guard enabled else { return false }
    if application.isEmpty { return true }
    return front == application && favorites.contains(application)
  }
}

extension ProfileBook {
  func adjacent(_ action: ShortcutAction) -> String? {
    let ordered = names
    guard action == .nextProfile || action == .previousProfile,
      ordered.count > 1, let activeName, let index = ordered.firstIndex(of: activeName)
    else { return nil }
    let offset = action == .nextProfile ? 1 : ordered.count - 1
    return ordered[(index + offset) % ordered.count]
  }
}
