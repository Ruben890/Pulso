import Foundation

struct ShortcutArchive: Codable {
  private let version: Int
  let rules: [ShortcutRule]

  init(rules: [ShortcutRule]) {
    version = 1
    self.rules = rules
  }

  static func decode(_ data: Data) -> [ShortcutRule]? {
    guard data.count <= 32768, let archive = try? JSONDecoder().decode(Self.self, from: data),
      archive.version == 1, !archive.rules.isEmpty, ShortcutRule.validSet(archive.rules)
    else { return nil }
    return archive.rules
  }
}
