import Foundation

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

func motionShortcutTests() throws {
  let suite = UUID().uuidString
  let defaults = UserDefaults(suiteName: suite)!
  defer { defaults.removePersistentDomain(forName: suite) }
  var profile = StickMotion()
  profile.gameOutput = true
  let devices = ["first", "second"].enumerated().map {
    GameMotorPower(connection: UInt64($0.offset + 1), percent: 90, registration: $0.element)
  }
  for name in ["first", "second"] {
    defaults.set(try JSONEncoder().encode(profile), forKey: StickMotion.key(name, game: ""))
  }
  func live(_ paused: Set<String>) throws -> [String: String] {
    try BluetoothGameSession.environment(
      [], library: URL(fileURLWithPath: "/test"), motors: devices, pausedMotion: paused,
      defaults: defaults)
  }
  let initial = try live([])
  let paused = try live(["first"])
  precondition(paused["PULSO_STICK_V1"] == profile.record(connection: 2))
  precondition(paused["PULSO_HAPTICS_V1"] == initial["PULSO_HAPTICS_V1"])
  let restored = try live([])
  precondition(restored == initial)
}
