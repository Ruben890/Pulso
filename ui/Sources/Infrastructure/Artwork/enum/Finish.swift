import AppKit

enum Finish {
  static let blue = 0x134EEA
  static let orange = 0xFF7814
  static let palette = [
    blue, 0x21C9B2, 0x8F50FF, 0xE44389, 0xED3939, orange, 0xFFDA32, 0xE8EAEE, 0x25282C,
  ]
  static func color(_ rgb: Int) -> NSColor {
    NSColor(
      srgbRed: CGFloat(rgb >> 16) / 255, green: CGFloat(rgb >> 8 & 255) / 255,
      blue: CGFloat(rgb & 255) / 255, alpha: 1)
  }
}
