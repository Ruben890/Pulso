import Foundation

extension Pad {
  var draftFile: URL {
    Self.folder.appendingPathComponent("Drafts").appendingPathComponent(key + ".json")
  }

  var hasDraft: Bool {
    !FileManager.default.fileExists(atPath: file.path)
      && FileManager.default.fileExists(atPath: draftFile.path)
  }

  func prepareDraft() throws {
    guard !FileManager.default.fileExists(atPath: file.path), !hasDraft else { return }
    try FileManager.default.createDirectory(
      at: draftFile.deletingLastPathComponent(), withIntermediateDirectories: true)
    let doc = ProfileDocument(settings: defaults, book: ProfileBook())
    try JSONEncoder().encode(doc).write(to: draftFile, options: .withoutOverwriting)
  }
}
