import AppKit

extension Glyph {
  var topImage: NSImage? {
    guard let asset = presentation.shoulders else { return nil }
    return NSImage(named: asset.rawValue)
  }
}
