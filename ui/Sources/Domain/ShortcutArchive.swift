import Foundation

struct ShortcutArchive: Codable {
  private let version: Int
  let rules: [ShortcutRule]

  init(rules: [ShortcutRule]) {
    version = 1
    self.rules = rules
  }

  static func valid(_ rules: [ShortcutRule]) -> Bool {
    guard rules.count <= 24, rules.allSatisfy({ $0.valid }),
      Set(rules.map { $0.id }).count == rules.count
    else { return false }
    return !rules.indices.contains { index in
      rules.prefix(index).contains { $0.conflicts(with: rules[index]) }
    }
  }

  static func decode(_ data: Data) -> [ShortcutRule]? {
    guard data.count <= 32768, let archive = try? JSONDecoder().decode(Self.self, from: data),
      archive.version == 1, !archive.rules.isEmpty, valid(archive.rules)
    else { return nil }
    return archive.rules
  }
}

extension ShortcutRule {
  func overlaps(_ other: Self) -> Bool {
    id != other.id && valid && other.valid && mask & other.mask != 0
  }
}
