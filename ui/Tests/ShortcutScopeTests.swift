func shortcutScopeTests() {
  let game = "/Applications/Test.app"
  let disabled = ShortcutScope(enabled: false, application: "")
  precondition(!disabled.permits(front: game, favorites: [game]))
  let specific = ShortcutScope(enabled: true, application: game)
  precondition(!specific.permits(front: nil, favorites: [game]))
  precondition(!specific.permits(front: game, favorites: []))
  precondition(!specific.permits(front: game + ".other", favorites: [game]))
  precondition(specific.permits(front: game, favorites: [game]))
  precondition(ShortcutScope(enabled: true, application: "").permits(front: nil, favorites: []))
  var profiles = ProfileBook()
  profiles.add("A", settings: Settings())
  precondition(profiles.adjacent(.nextProfile) == nil)
  profiles.add("B", settings: Settings())
  profiles.add("C", settings: Settings())
  precondition(profiles.adjacent(.nextProfile) == "A")
  precondition(profiles.adjacent(.previousProfile) == "B")
  precondition(profiles.adjacent(.vibration) == nil)
}
