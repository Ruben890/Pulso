import Foundation

enum ProfileCatalog {
  static let bundled = read(Bundle.main.resourceURL?.appendingPathComponent(ProfilePath.catalog))

  static func read(_ root: URL?) -> [DeviceProfile] {
    guard let root else { return [] }
    let fm = FileManager.default
    func entries(_ folder: URL) -> [URL] {
      let urls =
        (try? fm.contentsOfDirectory(
          at: folder, includingPropertiesForKeys: [.isDirectoryKey, .isSymbolicLinkKey],
          options: .skipsHiddenFiles)) ?? []
      return urls.filter {
        (try? $0.resourceValues(forKeys: [.isSymbolicLinkKey]).isSymbolicLink) == false
      }
    }
    let files = entries(root).flatMap { url in url.hasDirectoryPath ? entries(url) : [url] }
    return files.sorted { $0.path < $1.path }.compactMap { file in
      guard file.pathExtension == ProfilePath.fileExtension, let data = try? Data(contentsOf: file),
        let profile = try? JSONDecoder().decode(DeviceProfile.self, from: data), profile.enabled
      else { return nil }
      return profile
    }
  }
}
