extension Hub {
  func configureShortcuts() {
    lab.shortcuts.configure(ShortcutStore(pad: pad, profile: profiles.activeName).load())
    backgroundShortcuts.sync(reset: true)
  }

  func performShortcut(_ action: ShortcutAction) {
    guard active, !saving, !invalid else { return }
    shortcutHistory.record(action)
    switch action {
    case .toggleMotion: apps.toggleMotion(pad)
    case .gesture: motionServer.gesture(pad)
    case .recenter:
      lab.recenter()
      motionServer.center(pad)
    case .vibration:
      var updated = settings
      updated.vibrationEnabled = updated.vibrationEnabled == false
      save(updated, profiles: profiles)
    case .nextProfile, .previousProfile:
      guard let name = profiles.adjacent(action) else { return }
      activateProfile(name)
    }
    lab.message = localized(action.rawValue)
  }
}
