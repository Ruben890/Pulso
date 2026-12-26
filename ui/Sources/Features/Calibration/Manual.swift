import Foundation

extension Hub {
  func measureCircle(_ stick: Stick, from profile: Settings) async throws -> Settings {
    let current = pad
    let data = try await Bridge.run(["circle", "--device", current.id])
    guard current == pad, try await Bridge.scan().contains(current) else {
      throw CocoaError(.fileNoSuchFile)
    }
    var copy = profile
    try copy.applyCircle(data, stick: stick)
    return copy
  }
}
