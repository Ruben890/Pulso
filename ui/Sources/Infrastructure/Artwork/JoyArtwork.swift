import AppKit

struct JoyArtwork {
  private enum Layout { case left, right, pair }
  private let layout: Layout
  private let second: Bool

  init?(_ model: Glyph) {
    switch model {
    case .joyLeft, .joy2Left: layout = .left
    case .joyRight, .joy2Right: layout = .right
    case .joyPair, .joy2Pair: layout = .pair
    default: return nil
    }
    second = [.joy2Left, .joy2Right, .joy2Pair].contains(model)
  }

  func render(_ angle: Angle, compact: Bool) -> CGImage? {
    let scale: CGFloat = compact ? 1 : 3
    let size = NSSize(width: 300 * scale, height: 200 * scale)
    let image = NSImage(size: size, flipped: true) { _ in
      let transform = NSAffineTransform()
      transform.scale(by: scale)
      transform.concat()
      if layout != .right { draw(at: layout == .pair ? 99 : 150, left: true, angle: angle) }
      if layout != .left { draw(at: layout == .pair ? 201 : 150, left: false, angle: angle) }
      return true
    }
    return image.cgImage(forProposedRect: nil, context: nil, hints: nil)
  }

  private func draw(at x: CGFloat, left: Bool, angle: Angle) {
    let accent = left ? Finish.blue : Finish.orange
    let body = second ? 0x333539 : accent
    let rail: CGFloat = left ? 1 : -1
    if angle == .top {
      box(x, 100, 74, 35, 14, body)
      box(x, 94, 62, 16, 8, 0x191919)
      box(x, 109, 54, 9, 4, 0x222222)
      return
    }
    if angle == .side {
      box(x, 100, 36, 180, 15, body)
      box(x, 100, 22, 166, 9, 0x171717)
      for y in [55, 145] { box(x, CGFloat(y), 12, 29, 5, accent) }
      for i in 0..<4 { disc(x, 89 + CGFloat(i) * 7, 3, i == 0 ? 0x9BFF58 : 0x515151) }
      return
    }
    box(x, 100, 69, 184, 28, 0x151515)
    box(x, 102, 68, 180, 28, body)
    let edge = angle == .back ? -rail : rail
    box(x + edge * 21, 102, 25, 180, 6, body)
    box(x + edge * 33, 102, 5, 168, 2, second ? accent : 0x292929)
    if angle == .back {
      box(x, 33, 53, 32, 12, 0x242424)
      box(x + edge * 20, 59, 12, second ? 30 : 14, 6, 0x1C1C1C)
      for y in [68, 160] { disc(x - edge * 20, CGFloat(y), 4, 0x202020) }
      return
    }
    let stick: CGFloat = left ? 58 : 120
    let buttons: CGFloat = left ? 120 : 58
    disc(x, stick, 45, second ? accent : 0x202020)
    disc(x, stick, 39, 0x101010)
    disc(x, stick - 1, 33, 0x414141)
    disc(x, stick - 1, 28, 0x262626)
    box(x + rail * 19, 26, 13, 4, 1, 0x171717)
    if !left { box(x - 19, 26, 4, 13, 1, 0x171717) }
    for (i, offset) in [
      CGPoint(x: 0, y: -18), CGPoint(x: 18, y: 0), CGPoint(x: 0, y: 18), CGPoint(x: -18, y: 0),
    ].enumerated() {
      let cx = x + offset.x
      let cy = buttons + offset.y
      disc(cx, cy, 16, 0x121212)
      disc(cx, cy - 0.7, 14, 0x343434)
      let label = (left ? ["▲", "▶", "▼", "◀"] : ["X", "A", "B", "Y"])[i] as NSString
      let attrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.boldSystemFont(ofSize: 8), .foregroundColor: NSColor.white,
      ]
      label.draw(
        at: CGPoint(x: cx - label.size(withAttributes: attrs).width / 2, y: cy - 5.5),
        withAttributes: attrs)
    }
    box(x + rail * 14, 159, 14, 14, left ? 3 : 7, 0x202020)
    if second && !left { box(x + 10, 171, 12, 12, 3, 0x151515) }
  }

  private func box(
    _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat, _ color: Int
  ) {
    shade(
      NSBezierPath(
        roundedRect: NSRect(x: x - w / 2, y: y - h / 2, width: w, height: h), xRadius: r, yRadius: r
      ), color)
  }

  private func disc(_ x: CGFloat, _ y: CGFloat, _ d: CGFloat, _ color: Int) {
    shade(NSBezierPath(ovalIn: NSRect(x: x - d / 2, y: y - d / 2, width: d, height: d)), color)
  }

  private func shade(_ shape: NSBezierPath, _ color: Int) {
    let base = Finish.color(color)
    NSGradient(
      starting: base.highlight(withLevel: 0.15) ?? base,
      ending: base.shadow(withLevel: 0.28) ?? base)?.draw(in: shape, angle: 65)
  }
}
