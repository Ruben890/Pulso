import Foundation

extension ControllerTheme {
  static func read(from url: URL) throws -> Self {
    let file = try FileHandle(forReadingFrom: url)
    defer { try? file.close() }
    return try decode(file.read(upToCount: maxBytes + 1) ?? Data())
  }

  static func decode(_ data: Data) throws -> Self {
    guard data.count <= maxBytes else { throw CocoaError(.fileReadTooLarge) }
    let item = try JSONDecoder().decode(Self.self, from: data)
    guard item.version == 1, (25...100).contains(item.opacity),
      (1...36).contains(item.name.trimmingCharacters(in: .whitespacesAndNewlines).count),
      item.name.rangeOfCharacter(from: .controlCharacters) == nil,
      [item.shell, item.grip, item.accent].allSatisfy({ rgb($0) != nil })
    else { throw CocoaError(.fileReadCorruptFile) }
    return item
  }
}
