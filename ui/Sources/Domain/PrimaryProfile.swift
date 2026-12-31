import Foundation

extension ProfileBook {

  mutating func linkController(_ name: String, settings: Settings) throws {
    let match = names.first { $0.localizedCaseInsensitiveCompare(name) == .orderedSame }
    if let original = primaryName, let saved = entries[original] {
      if let match, match != original { throw LinkError.duplicate }
      entries.removeValue(forKey: original)
      entries[name] = saved
      if activeName == original { activeName = name }
    } else if let match {
      if match != name {
        entries[name] = entries.removeValue(forKey: match)
        if activeName == match { activeName = name }
      }
    } else {
      entries[name] = settings
    }
    primaryName = name
    if activeName == nil { activeName = name }
  }
}
