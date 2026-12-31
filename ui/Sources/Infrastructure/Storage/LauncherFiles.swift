import Foundation

struct LauncherFiles {
  private init() {}

  static func hasUSBAdapter(in folder: URL) -> Bool {
    FileManager.default.fileExists(
      atPath: folder.appendingPathComponent(BundlePath.usbLibrary).path)
  }

  static func prepareSupportFolder() throws -> URL {
    let folder = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(
      ProfilePath.support)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    return folder
  }
}
