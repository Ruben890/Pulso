import Foundation

extension Pad {
  var file: URL {
    if editable && !isBluetooth {
      return Self.folder.appendingPathComponent(key + ProfilePath.suffix)
    }
    return Self.folder.appendingPathComponent(ProfilePath.local).appendingPathComponent(
      (linkedKey() ?? key) + ProfilePath.suffix)
  }
  static let folder = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(
    ProfilePath.support)
}

extension ProfileDocument {
  static func read(_ pad: Pad) throws -> Self {
    let source = pad.hasDraft ? pad.draftFile : pad.file
    guard FileManager.default.fileExists(atPath: source.path) else {
      return Self(settings: pad.defaults, book: ProfileBook())
    }
    return try JSONDecoder().decode(Self.self, from: Data(contentsOf: source))
  }
}

extension Pad {
  var defaults: Settings {
    var value = Settings()
    if let zones = profile?.zones { value.percent = zones }
    return value
  }
}

extension Settings {
  func write(_ pad: Pad, profiles: ProfileBook? = nil) throws {
    let book = try profiles ?? ProfileDocument.read(pad).book
    let document = ProfileDocument(settings: self, book: book)

    try FileManager.default.createDirectory(
      at: pad.file.deletingLastPathComponent(), withIntermediateDirectories: true)
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    let draft = pad.hasDraft
    try (encoder.encode(document) + Data([10])).write(to: pad.file, options: .atomic)
    if draft { try? FileManager.default.removeItem(at: pad.draftFile) }
  }

}
