import CoreGraphics
import Foundation

enum SurfaceRenderer {
  private static func blend(_ pattern: SurfacePattern, _ x: Int, _ y: Int) -> Int {
    switch pattern {
    case .solid, .camo, .armor, .pixels, .chevron: return 0
    case .glass: return (x + y * 2) % 132 < 13 ? 120 : 10
    case .stripes: return (x + y / 2) % 58 < 12 ? 205 : 0
    }
  }

  private static func camo(_ x: Double, _ y: Double) -> Int {
    // Smooth thresholds in continuous UV coordinates, independent of display scale.
    let u = x + 8 * sin(y * 0.073) + 3 * sin((x - y) * 0.15)
    let v = y + 9 * sin(x * 0.046) + 4 * cos((x + y) * 0.102)
    let wave =
      sin(0.054 * u + 0.108 * v) + 0.83 * cos(0.109 * v - 0.031 * u) + 0.41
      * sin(0.15 * u + 0.17 * v) + 0.23 * cos(0.24 * v - 0.13 * u)
    func band(_ level: Double) -> Double {
      let t = max(0, min(1, 0.5 + (wave - level) * 4.1))
      return t * t * (3 - 2 * t)
    }
    return Int(-134 + 73 * band(-0.91) + 61 * band(-0.1) + 143 * band(1.05))
  }

  static func draw(_ image: CGImage, mask: CGImage, theme: ControllerTheme, protectFace: Bool)
    -> CGImage
  {
    let w = image.width
    let h = image.height
    func surface(_ input: CGImage) -> CGContext? {
      guard
        let ctx = CGContext(
          data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
          space: CGColorSpaceCreateDeviceRGB(),
          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
      else { return nil }
      ctx.draw(input, in: CGRect(x: 0, y: 0, width: w, height: h))
      return ctx
    }
    guard let output = surface(image), let original = surface(mask),
      let accent = ControllerTheme.rgb(theme.accent)
    else { return image }
    let art = ThemeCanvas.render(theme, width: w, height: h)
    return withExtendedLifetime((original, art)) {
      let decal = art?.data?.assumingMemoryBound(to: UInt8.self)
      guard let dest = output.data?.assumingMemoryBound(to: UInt8.self),
        let src = original.data?.assumingMemoryBound(to: UInt8.self)
      else { return image }
      let tint = [accent >> 16, (accent >> 8) & 255, accent & 255]
      for y in 0..<h {
        for x in 0..<w {
          let i = (y * w + x) * 4
          let r = Int(src[i])
          let g = Int(src[i + 1])
          let b = Int(src[i + 2])
          let u = Double(x) * 400 / Double(w)
          let v = Double(y) * 400 / Double(w)
          if protectFace && abs(u - 299) + abs(v - 92) < 41 {
            for c in 0..<4 { dest[i + c] = src[i + c] }
            continue
          }
          let body = b > g && g >= r
          let handle = r > g && g > b
          guard dest[i + 3] > 12, body || handle, abs(r - b) > 15 else { continue }
          let weight = theme.pattern == .camo ? camo(u, v) : blend(theme.pattern, Int(u), Int(v))
          let strength = min(100, (abs(r - b) - 15) * 2)
          let opacity = 100 - (100 - theme.opacity) * strength / 100
          let alpha = Int(dest[i + 3])
          for c in 0..<3 {
            let base = Int(dest[i + c])
            let change = weight > 0 ? min(alpha, tint[c] * abs(r - b) / 213 + min(r, b)) : min(r, b)
            let mixed = base + (change - base) * abs(weight) * strength / 25500
            var material = mixed
            if let decal, decal[i + 3] > 0 {
              let coverage = Int(decal[i + 3]) * strength
              let shade = min(255, abs(r - b) + min(r, b) + 12)
              let detail = Int(decal[i + c]) * shade / 255
              material = mixed * (25500 - coverage) / 25500 + detail * strength / 100
            }
            dest[i + c] = UInt8(clamping: min(alpha, material) * opacity / 100)
          }
          dest[i + 3] = UInt8(alpha * opacity / 100)
        }
      }
      return output.makeImage() ?? image
    }
  }
}
