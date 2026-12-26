import Foundation

func shortcutTests() throws {
  let high = Int.min
  var rule = ShortcutRule(buttons: [63])
  for trigger in ShortcutTrigger.allCases {
    rule.trigger = trigger
    rule.buttons = trigger == .chord || trigger == .sequence ? [63, 0] : [63]
    let data = try JSONEncoder().encode(rule)
    let decoded = try JSONDecoder().decode(ShortcutRule.self, from: data)
    precondition(decoded == rule && decoded.valid)
    var engine = ShortcutEngine([rule])
    precondition(engine.sample(high, milliseconds: 0).isEmpty)
    precondition(engine.sample(0, milliseconds: 1).isEmpty)
    let initial = engine.sample(high, milliseconds: 10)
    precondition(initial.isEmpty == (trigger != .press))
    switch trigger {
    case .press: precondition(engine.sample(high, milliseconds: 11).isEmpty)
    case .release: precondition(engine.sample(0, milliseconds: 11) == [.vibration])
    case .hold:
      precondition(engine.sample(high, milliseconds: 359).isEmpty)
      precondition(engine.sample(high, milliseconds: 360) == [.vibration])
      precondition(engine.sample(high, milliseconds: 1000).isEmpty)
    case .doublePress:
      _ = engine.sample(0, milliseconds: 100)
      precondition(engine.sample(high, milliseconds: 200) == [.vibration])
    case .chord, .sequence:
      precondition(engine.sample(high | 1, milliseconds: 200) == [.vibration])
      precondition(engine.sample(high | 1, milliseconds: 800).isEmpty)
    }
  }
  precondition(!ShortcutRule(buttons: [64]).valid)
  precondition(!ShortcutRule(buttons: [1, 1], trigger: .chord).valid)
  var engine = ShortcutEngine([
    ShortcutRule(buttons: [1]),
    ShortcutRule(buttons: [0, 1], trigger: .chord, action: .nextProfile, priority: 2),
  ])
  _ = engine.sample(0, milliseconds: 0)
  precondition(engine.sample(3, milliseconds: 1) == [.nextProfile])
  _ = engine.sample(0, milliseconds: 2)
  precondition(engine.sample(3, milliseconds: 3).isEmpty)
}

func shortcutStoreTests() {
  let suite = UUID().uuidString
  let defaults = UserDefaults(suiteName: suite)!
  defer { defaults.removePersistentDomain(forName: suite) }
  let store = ShortcutStore(pad: .empty, profile: "A")
  let rule = ShortcutRule(buttons: [1, 2], trigger: .sequence)
  store.save([rule], in: defaults)
  precondition(store.load(from: defaults) == [rule])
  precondition(ShortcutStore(pad: .empty, profile: "B").load(from: defaults).isEmpty)
  var previous = ProfileBook()
  try! previous.linkController("A", settings: Settings())
  previous.add("Other", settings: Settings())
  var linked = previous
  try! linked.linkController("B", settings: Settings())
  ShortcutStore.followLink(.empty, from: previous, to: linked, in: defaults)
  precondition(store.load(from: defaults).isEmpty)
  let renamed = ShortcutStore(pad: .empty, profile: "B")
  precondition(renamed.load(from: defaults) == [rule])
  precondition(ShortcutStore(pad: .empty, profile: "Other").load(from: defaults).isEmpty)
  ShortcutStore.followLink(.empty, from: linked, to: linked, in: defaults)
  precondition(renamed.load(from: defaults) == [rule])
  defaults.set(Data([0]), forKey: store.key)
  precondition(store.load(from: defaults).isEmpty)
}
