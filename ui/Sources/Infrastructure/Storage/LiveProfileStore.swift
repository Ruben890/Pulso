import Foundation

final class LiveProfileStore {
  let token = UUID().uuidString
  private let directory: URL
  private var last: Data?

  init?(initial: [String: String]) {
    directory = URL(fileURLWithPath: LiveProfile.directoryPrefix + token, isDirectory: true)
    guard mkdir(directory.path, 0o700) == 0 else { return nil }
    do { try publish(initial) } catch {
      close()
      return nil
    }
  }

  func close() {
    try? FileManager.default.removeItem(at: directory.appendingPathComponent(LiveProfile.settings))
    _ = rmdir(directory.path)
  }

  func publish(_ values: [String: String]) throws {
    guard let payload = LiveProfilePayload(environment: values) else { return }
    let data = Data(payload.encoded.utf8)
    guard data != last else { return }
    try data.write(to: directory.appendingPathComponent(LiveProfile.settings), options: .atomic)
    last = data
  }
}
