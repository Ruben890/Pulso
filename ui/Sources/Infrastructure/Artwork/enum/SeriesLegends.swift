import AppKit

enum SeriesLegends {
  static func draw(on image: CGImage) -> CGImage {
    let bitmap = NSBitmapImageRep(cgImage: image)
    guard let context = NSGraphicsContext(bitmapImageRep: bitmap) else { return image }
    NSGraphicsContext.saveGraphicsState()
    defer { NSGraphicsContext.restoreGraphicsState() }
    NSGraphicsContext.current = context
    let scale = CGFloat(image.width) / 768
    context.cgContext.scaleBy(x: scale, y: scale)
    let markers = Glyph.series.frontMarkers
    let colors: [NSColor] = [.systemGreen, .systemRed, .cyan, .systemYellow]
    for (index, button) in Glyph.series.buttons.prefix(4).enumerated() {
      guard let marker = markers[index] else { continue }
      let label = button.name
      let color = colors[index]
      let x = marker.center.x * 768
      let y = marker.center.y * 512
      let style: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 30, weight: .bold), .foregroundColor: color,
      ]
      let size = label.size(withAttributes: style)
      label.draw(
        at: CGPoint(x: x - size.width / 2, y: CGFloat(image.height) / scale - y - size.height / 2),
        withAttributes: style)
    }
    return bitmap.cgImage ?? image
  }
}
