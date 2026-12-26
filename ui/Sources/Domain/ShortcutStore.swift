import Foundation

struct ShortcutStore {
  let key: String

  init(pad: Pad, profile: String?) {
    key = "shortcuts.v1." + pad.sharedKey + "." + Data((profile ?? "").utf8).base64EncodedString()
  }

  func load(from defaults: UserDefaults = .standard) -> [ShortcutRule] {
    guard let data = defaults.data(forKey: key), data.count <= 32768,
      let rules = try? JSONDecoder().decode([ShortcutRule].self, from: data),
      ShortcutArchive.valid(rules)
    else { return [] }
    return rules
  }

  func save(_ rules: [ShortcutRule], in defaults: UserDefaults = .standard) {
    guard ShortcutArchive.valid(rules),
      let data = try? JSONEncoder().encode(rules)
    else { return }
    defaults.set(data, forKey: key)
  }
}
