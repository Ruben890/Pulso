import Foundation

struct ShortcutStore {
  let key: String

  init(pad: Pad, profile: String?) {
    key =
      PreferenceKey.shortcuts + pad.sharedKey + "."
      + Data((profile ?? "").utf8).base64EncodedString()
  }

  func load(from defaults: UserDefaults = .standard) -> [ShortcutRule] {
    guard let data = defaults.data(forKey: key), data.count <= 32768,
      let rules = try? JSONDecoder().decode([ShortcutRule].self, from: data),
      ShortcutRule.validSet(rules)
    else { return [] }
    return rules
  }

  func save(_ rules: [ShortcutRule], in defaults: UserDefaults = .standard) {
    guard ShortcutRule.validSet(rules),
      let data = try? JSONEncoder().encode(rules)
    else { return }
    defaults.set(data, forKey: key)
  }

  static func followLink(
    _ pad: Pad, from previous: ProfileBook, to linked: ProfileBook,
    in defaults: UserDefaults = .standard
  ) {
    guard let name = linked.primaryName, linked.entries[name] != nil,
      let old = previous.names.first(where: { linked.entries[$0] == nil })
    else { return }
    let source = ShortcutStore(pad: pad, profile: old)
    let destination = ShortcutStore(pad: pad, profile: name)
    destination.save(source.load(from: defaults), in: defaults)
    defaults.removeObject(forKey: source.key)
  }
}
