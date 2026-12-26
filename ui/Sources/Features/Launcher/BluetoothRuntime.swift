import Foundation

enum BluetoothRuntime {
  private static func architectures(_ url: URL) -> Set<Int> {
    guard let values = CFBundleCopyExecutableArchitecturesForURL(url as CFURL) as? [NSNumber] else {
      return []
    }
    return Set(values.map(\.intValue))
  }

  static func library(for game: Bundle) -> URL? {
    guard let executable = game.executableURL,
      let adapter = Bundle.main.privateFrameworksURL?.appendingPathComponent("PulsoSDL3.dylib")
    else { return nil }

    let supported = architectures(executable).intersection(architectures(adapter))
    guard !supported.isEmpty else { return nil }
    let folders = [game.privateFrameworksURL, executable.deletingLastPathComponent()]
    let names = ["libSDL3.dylib", "libSDL3.0.dylib", "SDL3.framework/SDL3"]
    for folder in folders.compactMap({ $0 }) {
      for name in names {
        let candidate = folder.appendingPathComponent(name)
        if FileManager.default.isReadableFile(atPath: candidate.path),
          !architectures(candidate).isDisjoint(with: supported)
        {
          return adapter
        }
      }
    }
    return nil
  }
}
