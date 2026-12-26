import Foundation

struct ControllerRemoval {
  let device: Pad
  let folder: URL

  func removeFiles(
    discard: (URL) throws -> Void = {
      try FileManager.default.trashItem(at: $0, resultingItemURL: nil)
    }
  ) throws {
    let manager = FileManager.default
    let name = device.key + ".json"
    let directories = [
      folder.appendingPathComponent("Drafts"), folder.appendingPathComponent("Local"), folder,
    ]
    for directory in directories {
      let file = directory.appendingPathComponent(name)
      guard manager.fileExists(atPath: file.path) else { continue }
      let values = try file.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey])
      guard values.isRegularFile == true, values.isSymbolicLink != true,
        directory.resolvingSymlinksInPath().standardizedFileURL.path
          == directory.standardizedFileURL.path
      else { throw CocoaError(.fileWriteNoPermission) }
      try discard(file)
    }
  }
}
