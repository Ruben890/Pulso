import Foundation

struct LabHistory: Codable {
  let result: LabResult
  let date: Date
  let original: String

  static func key(_ legacyKey: String) -> String { PreferenceKey.historyVersion + legacyKey }

  func save(_ legacyKey: String, in defaults: UserDefaults = .standard) {
    defaults.set(try? PropertyListEncoder().encode(self), forKey: Self.key(legacyKey))
    defaults.set(original, forKey: legacyKey)
  }

  static func remove(_ legacyKey: String, from defaults: UserDefaults = .standard) {
    defaults.removeObject(forKey: key(legacyKey))
    defaults.removeObject(forKey: legacyKey)
  }

  static func display(_ data: Data, legacy: String) -> String {
    // An older Pulso can still overwrite or clear the original preference.
    guard let record = try? PropertyListDecoder().decode(Self.self, from: data),
      record.original == legacy
    else { return legacy }
    return record.result.text
  }

  static func summary(_ text: String) -> String {
    let separator: Character = "·"
    return String(text.prefix { $0 != separator })
  }
}
