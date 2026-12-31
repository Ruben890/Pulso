struct ControllerTheme: Hashable {
  let version: Int
  let name: String
  let pattern: SurfacePattern
  let shell, grip, accent: String
  let opacity: Int

  static let maxBytes = 16384

  static func rgb(_ value: String) -> Int? {
    guard value.utf8.count == 7, value.first == "#", value.dropFirst().allSatisfy({ $0.isHexDigit })
    else { return nil }
    return Int(value.dropFirst(), radix: 16)
  }
}
