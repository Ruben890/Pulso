import AppKit

@MainActor final class GameProfileFeed {
  var pausedMotion = Set<String>()
  private let store: LiveProfileStore
  var token: String { store.token }

  init?(initial: [String: String]) {
    guard let store = LiveProfileStore(initial: initial) else { return nil }
    self.store = store
  }

  func close() { store.close() }

  func follow(
    _ app: NSRunningApplication, next: @escaping @MainActor () throws -> [String: String]?
  ) {
    Task {
      defer { close() }
      while !app.isTerminated && !Task.isCancelled {
        do {
          try await Task.sleep(for: .seconds(1))
          guard let update = try next() else { return }
          try store.publish(update)
        } catch is CancellationError { return } catch { continue }
      }
    }
  }
}
