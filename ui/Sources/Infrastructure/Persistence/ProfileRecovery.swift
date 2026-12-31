import Foundation

struct ProfileRecovery: Identifiable {
  let id: URL
  let source: String
  let settings: Settings

  static func candidates(for pad: Pad, root: URL) -> [Self] {
    let folder = pad.isBluetooth ? root.appendingPathComponent(ProfilePath.local) : root
    let prefix =
      pad.modelPrefix + (pad.isBluetooth ? ProfilePath.wirelessPrefix : ProfilePath.portPrefix)
    guard pad.hasPortIdentity || pad.isBluetooth, pad.editable else { return [] }
    var files =
      ((try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil))
      ?? []).filter {
        $0.pathExtension == ProfilePath.fileExtension && $0.lastPathComponent.hasPrefix(prefix)
      }
    if pad.hasPortIdentity {
      files.append(
        root.appendingPathComponent(ProfilePath.local).appendingPathComponent(
          pad.modelPrefix + ProfilePath.suffix))
    }
    return files.sorted { $0.path < $1.path }.prefix(128).compactMap { file in
      let key = file.deletingPathExtension().lastPathComponent
      let suffix = String(key.dropFirst(prefix.count))
      guard key != pad.key, !suffix.contains(ProfilePath.extensionSeparator),
        file.resolvingSymlinksInPath().standardizedFileURL.path == file.standardizedFileURL.path,
        let metadata = try? file.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey]),
        metadata.isRegularFile == true, let size = metadata.fileSize, size <= 65536,
        let data = try? Data(contentsOf: file),
        let doc = try? JSONDecoder().decode(ProfileDocument.self, from: data)
      else { return nil }
      let name = doc.book.activeName ?? localized(CommonMessage.previousProfile)
      return Self(
        id: file, source: suffix.isEmpty ? name : name + " · " + String(suffix.suffix(10)),
        settings: doc.settings)
    }
  }

  func copy(into original: ProfileBook) -> ProfileBook {
    var book = original
    for index in 1...(original.entries.count + 1) {
      let name = localized(CommonMessage.copy) + " " + String(index)
      if book.canAdd(name) {
        book.add(name, settings: settings)
        break
      }
    }
    return book
  }
}
