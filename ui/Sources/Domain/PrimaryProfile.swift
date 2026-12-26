import Foundation

extension ProfileBook {
  enum LinkError: Error { case duplicate }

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

enum ControllerLinkAction {
  case registration, rename, migration
}

extension ProfileDocument {
  func linked(to name: String, action: ControllerLinkAction) throws -> Self {
    var book = self.book
    try book.linkController(name, settings: settings)
    if action == .registration { book.activeName = book.primaryName }
    let value = book.activeName.flatMap { book.entries[$0] } ?? settings
    return Self(settings: value, book: book)
  }
}
