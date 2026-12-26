import Foundation

struct ControlPlacement: Identifiable, Codable, Equatable {
  var id: Int
  var label: String
  var angle: Angle
  var x = 0.5
  var y = 0.5

  var valid: Bool {
    (10..<64).contains(id) && (0.08...0.92).contains(x) && (0.08...0.92).contains(y)
      && (1...8).contains(label.count) && label.utf8.count <= 32
      && label.rangeOfCharacter(from: .controlCharacters) == nil
      && !label.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
  }

  static func read(_ data: Data) -> [Self] {
    guard data.count <= 16384, let entries = try? JSONDecoder().decode([Self].self, from: data),
      entries.count <= 54, Set(entries.map { $0.id }).count == entries.count,
      entries.allSatisfy({ $0.valid })
    else { return [] }
    return entries
  }

  static func update(_ data: Data, entry: Self, observed: Int, remove: Bool = false) -> Data {
    guard (10..<64).contains(entry.id) else { return data }
    var entries = read(data).filter { $0.id != entry.id }
    if !remove {
      guard entry.valid, observed & (1 << entry.id) != 0 else { return data }
      entries.append(entry)
    }
    return (try? JSONEncoder().encode(entries)) ?? data
  }
}
