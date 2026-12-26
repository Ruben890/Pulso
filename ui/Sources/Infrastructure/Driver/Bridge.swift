import Foundation

enum Bridge {
  enum Failure: Error { case missingPermission }
  static let permissionDenied: Int32 = 77
  static let bin = Bundle.main.bundleURL.appendingPathComponent("Contents/MacOS")
  static let adapter = Bundle.main.bundleURL.appendingPathComponent(
    "Contents/Helpers/ControllerAdapter.app/Contents/MacOS/controller-adapter")

  static func run(_ args: [String], tool: URL = bin.appendingPathComponent("controllerctl"))
    async throws -> Data
  {
    try await Task.detached {
      let proc = Process()
      let pipe = Pipe()
      proc.executableURL = tool
      proc.arguments = args
      proc.standardOutput = pipe
      try proc.run()
      let data = pipe.fileHandleForReading.readDataToEndOfFile()
      proc.waitUntilExit()
      if proc.terminationStatus == permissionDenied { throw Failure.missingPermission }
      guard proc.terminationStatus == 0 else { throw CocoaError(.executableRuntimeMismatch) }
      return data
    }.value
  }

  static func remembered() async -> [Pad]? {
    guard let data = try? await run(["paired", "--json", "--all"]) else { return nil }
    return try? JSONDecoder().decode([Pad].self, from: data).filter {
      $0.isBluetooth && $0.protocol == .paired
    }
  }

  static func scan() async throws -> [Pad] {
    try await JSONDecoder().decode(
      [Pad].self, from: run(["devices", "--json", "--identified", "--bluetooth"]))
  }
}
