struct ShortcutScope: Equatable {
  let enabled: Bool
  let application: String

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
