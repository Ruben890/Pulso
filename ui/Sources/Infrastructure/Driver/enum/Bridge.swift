import Foundation

enum Bridge {
  enum Failure: Error { case missingPermission }
  static let permissionDenied: Int32 = 77
  static let bin = Bundle.main.bundleURL.appendingPathComponent(BundlePath.binaries)
  static let adapter = Bundle.main.bundleURL.appendingPathComponent(
    BundlePath.helper)

  static func run(
    _ args: [String], tool: URL = bin.appendingPathComponent(DriverCommand.executable)
  )
    async throws -> Data
  {
    let output = try await ToolRunner().run(tool, arguments: args)
    if output.status == permissionDenied { throw Failure.missingPermission }
    guard output.status == 0 else { throw CocoaError(.executableRuntimeMismatch) }
    return output.data
  }

  static func remembered() async -> [Pad]? {
    guard let data = try? await run(DriverCommand.remembered) else { return nil }
    return try? JSONDecoder().decode([Pad].self, from: data).filter {
      $0.isBluetooth && $0.protocol == .paired
    }
  }

  static func scan() async throws -> [Pad] {
    try await JSONDecoder().decode(
      [Pad].self, from: run(DriverCommand.scan))
  }
}
