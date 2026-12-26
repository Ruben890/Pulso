import AppKit

@MainActor final class GameProfileFeed {
  var pausedMotion = Set<String>()
  let token = UUID().uuidString
  private let directory: URL
  private var last: Data?

  init?(initial: [String: String]) {
    directory = URL(fileURLWithPath: "/private/tmp/pulso-live-" + token, isDirectory: true)
    guard mkdir(directory.path, 0o700) == 0 else { return nil }
    do { try publish(initial) } catch {
      close()
      return nil
    }
  }

  func close() {
    try? FileManager.default.removeItem(at: directory.appendingPathComponent("settings"))
    _ = rmdir(directory.path)
  }

  private func publish(_ values: [String: String]) throws {
    guard let map = values["PULSO_BLE_V1"], let power = values["PULSO_HAPTICS_V1"],
      let stick = values["PULSO_STICK_V1"], !power.isEmpty
    else { return }
    let data = Data([map, power, stick, "END"].joined(separator: "\n").utf8)
    guard data != last else { return }
    try data.write(to: directory.appendingPathComponent("settings"), options: .atomic)
    last = data
  }

  func follow(
    _ app: NSRunningApplication, next: @escaping @MainActor () throws -> [String: String]?
  ) {
    Task {
      defer { close() }
      while !app.isTerminated && !Task.isCancelled {
        do {
          try await Task.sleep(for: .seconds(1))
          guard let update = try next() else { return }
          try publish(update)
        } catch is CancellationError { return } catch { continue }
      }
    }
  }
}
