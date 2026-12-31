import Foundation

// Artwork coordinates in a 300 × 200 reference panel, measured from the upper left.
struct ButtonMarker {
  let center: CGPoint
  let diameter: CGFloat

  init(_ x: CGFloat, _ y: CGFloat, _ size: CGFloat = 24) {
    center = CGPoint(x: x / 300, y: y / 200)
    diameter = size / 300
  }
}

extension Glyph {
  var frontMarkers: [Int: ButtonMarker] { presentation.layout.front }

  var shoulderMarkers: [CGPoint] { presentation.layout.shoulders }
}
