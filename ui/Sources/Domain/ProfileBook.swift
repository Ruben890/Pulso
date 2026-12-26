import Foundation

struct ProfileBook: Codable, Equatable {
  var activeName: String?
  var primaryName: String?
  var entries: [String: Settings] = [:]

  var names: [String] {
    entries.keys.sorted { $0.localizedStandardCompare($1) == .orderedAscending }
  }

  func canAdd(_ name: String) -> Bool {
    let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
    return !trimmed.isEmpty && trimmed.count <= 40
      && !names.contains { $0.localizedCaseInsensitiveCompare(trimmed) == .orderedSame }
  }

  mutating func add(_ name: String, settings: Settings) {
    guard canAdd(name) else { return }
    let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
    activeName = clean
    entries[clean] = settings
  }

  func canRemove(_ name: String) -> Bool {
    entries.count > 1 && name != primaryName && entries[name] != nil
  }

  mutating func remove(_ name: String) {
    guard canRemove(name) else { return }
    entries.removeValue(forKey: name)
    if activeName == name { activeName = primaryName ?? names.first }
  }
}

// Keep the driver's existing top-level keys when storing the named presets.
struct ProfileDocument: Codable {
  var settings: Settings
  var book: ProfileBook
  enum Fields: String, CodingKey { case profiles }

  init(settings: Settings, book: ProfileBook) {
    self.settings = settings
    self.book = book
    if let name = book.activeName { self.book.entries[name] = settings }
  }

  init(from decoder: Decoder) throws {
    settings = try Settings(from: decoder)
    let fields = try decoder.container(keyedBy: Fields.self)
    book = try fields.decodeIfPresent(ProfileBook.self, forKey: .profiles) ?? ProfileBook()
    try settings.validate()
    for value in book.entries.values { try value.validate() }
    if let name = book.activeName, book.entries[name] != settings {
      throw CocoaError(.fileReadCorruptFile)
    }
  }

  func encode(to encoder: Encoder) throws {
    try settings.encode(to: encoder)
    var fields = encoder.container(keyedBy: Fields.self)
    try fields.encode(book, forKey: .profiles)
  }
}

extension Settings {
  func validate() throws {
    guard vibrationPattern?.valid != false, (1...100).contains(vibrationStrength ?? 100),
      extraButtons == nil || extraButtons?.sorted() == Array(10..<64),
      buttons.sorted() == Array(0..<10),
      percent.count == 2,
      percent.allSatisfy({ (0...35).contains($0) })
    else { throw CocoaError(.fileReadCorruptFile) }
    if let travel = travel,
      travel.count != 8 || !travel.allSatisfy({ (65...100).contains($0) })
    {
      throw CocoaError(.fileReadCorruptFile)
    }
    if let curve = triggerCurve, !TriggerCurve.valid(curve) {
      throw CocoaError(.fileReadCorruptFile)
    }
  }
}
