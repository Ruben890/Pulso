import Foundation

enum BluetoothRuntime {
  static func library(for game: Bundle) -> URL? {
    let folders = [game.privateFrameworksURL, game.executableURL?.deletingLastPathComponent()]
    let names = ["libSDL3.dylib", "libSDL3.0.dylib", "SDL3.framework/SDL3"]
    guard
      folders.compactMap({ $0 }).contains(where: { folder in
        names.contains {
          FileManager.default.fileExists(atPath: folder.appendingPathComponent($0).path)
        }
      })
    else { return nil }
    return Bundle.main.privateFrameworksURL?.appendingPathComponent("PulsoSDL3.dylib")
  }
}
