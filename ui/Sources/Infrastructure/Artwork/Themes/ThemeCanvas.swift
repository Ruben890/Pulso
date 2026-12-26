import CoreGraphics
import Foundation

struct ThemeCanvas {
  let context: CGContext
  let accent: Int

  static func render(_ theme: ControllerTheme, width: Int, height: Int) -> CGContext? {
    guard [.armor, .pixels, .chevron].contains(theme.pattern),
      let ctx = CGContext(
        data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
      let accent = ControllerTheme.rgb(theme.accent)
    else { return nil }
    ctx.translateBy(x: 0, y: CGFloat(height))
    ctx.scaleBy(x: CGFloat(width) / 400, y: -CGFloat(width) / 400)
    let canvas = Self(context: ctx, accent: accent)
    switch theme.pattern {
    case .armor: canvas.armor()
    case .pixels: canvas.platforms()
    case .chevron: canvas.crest()
    default: break
    }
    return ctx
  }

  func paint(_ rgb: Int, _ opacity: CGFloat = 1) {
    context.setFillColor(
      red: CGFloat(rgb >> 16) / 255, green: CGFloat(rgb >> 8 & 255) / 255,
      blue: CGFloat(rgb & 255) / 255, alpha: opacity)
  }

  func rect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) {
    context.fill(CGRect(x: x, y: y, width: w, height: h))
  }

  func shape(_ coordinates: [CGFloat]) {
    context.beginPath()
    for i in stride(from: 0, to: coordinates.count, by: 2) {
      let point = CGPoint(x: coordinates[i], y: coordinates[i + 1])
      if i == 0 { context.move(to: point) } else { context.addLine(to: point) }
    }
    context.closePath()
    context.fillPath()
  }

  func mirrored(_ draw: () -> Void) {
    draw()
    context.saveGState()
    context.translateBy(x: 400, y: 0)
    context.scaleBy(x: -1, y: 1)
    draw()
    context.restoreGState()
  }
}
