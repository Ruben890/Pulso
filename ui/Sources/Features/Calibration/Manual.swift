import Foundation

extension Hub {
  func measureCircle(_ stick: Stick, from profile: Settings) async throws -> Settings {
    let current = pad
    let data = try await Bridge.run(current.arguments(for: .circle))
    guard current == pad,
      try await Bridge.scan().contains(where: {
        $0.id == current.id && $0.registrationKey == current.registrationKey
      })
    else {
      throw CocoaError(.fileNoSuchFile)
    }
    var copy = profile
    try copy.applyCircle(data, stick: stick)
    return copy
  }
}
