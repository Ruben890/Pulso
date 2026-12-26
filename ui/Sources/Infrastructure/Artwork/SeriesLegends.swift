import AppKit

enum SeriesLegends {
  static func draw(on image: CGImage) -> CGImage {
    let bitmap = NSBitmapImageRep(cgImage: image)
    guard let context = NSGraphicsContext(bitmapImageRep: bitmap) else { return image }
    NSGraphicsContext.saveGraphicsState()
    defer { NSGraphicsContext.restoreGraphicsState() }
    NSGraphicsContext.current = context
    // Button centers in the front panel of the Series sheet.
    let buttons: [(String, CGFloat, CGFloat, NSColor)] = [
      ("Y", 557, 125, .systemYellow), ("X", 513, 169, .cyan),
      ("B", 601, 169, .systemRed), ("A", 557, 213, .systemGreen),
    ]
    for (label, x, y, color) in buttons {
      let style: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 30, weight: .bold), .foregroundColor: color,
      ]
      let size = label.size(withAttributes: style)
      label.draw(
        at: CGPoint(x: x - size.width / 2, y: CGFloat(image.height) - y - size.height / 2),
        withAttributes: style)
    }
    return bitmap.cgImage ?? image
  }
}
