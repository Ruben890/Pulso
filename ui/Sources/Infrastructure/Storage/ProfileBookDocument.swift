import Foundation

// Keep the driver's existing top-level keys when storing the named presets.
extension ProfileDocument: Codable {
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
