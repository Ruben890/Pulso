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

  static func draw(
    _ image: CGImage, shell: Int, grip: Int, theme: ControllerTheme?, cleanAlpha: Bool,
    protectFace: Bool
  ) -> CGImage {
    let w = image.width
    let h = image.height
    // Materialize only the selected quadrant. A cropped CGImage otherwise retains the entire sheet.
    guard
      let output = CGContext(
        data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
    else { return image }
    output.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
    guard cleanAlpha || shell != Finish.blue || grip != Finish.orange || theme != nil else {
      return output.makeImage() ?? image
    }
    let weights =
      theme?.pattern == .camo && w == Camouflage.width && h == Camouflage.height
      ? Camouflage.weights : nil
    let accent = theme.flatMap { ControllerTheme.rgb($0.accent) } ?? 0
    let art = theme.flatMap { ThemeCanvas.render($0, width: w, height: h) }
    return withExtendedLifetime(art) {
      let decal = art?.data?.assumingMemoryBound(to: UInt8.self)
      guard let dest = output.data?.assumingMemoryBound(to: UInt8.self) else { return image }
      let tint = [accent >> 16, (accent >> 8) & 255, accent & 255]
      for y in 0..<h {
        for x in 0..<w {
          let i = (y * w + x) * 4
          let originalAlpha = Int(dest[i + 3])
          if originalAlpha == 0 { continue }
          if cleanAlpha && originalAlpha < 253 {
            let mask = max(0, originalAlpha * 12 - 2780)
            for c in 0..<4 { dest[i + c] = UInt8(Int(dest[i + c]) * mask / 255) }
            if mask == 0 { continue }
          }
          let r = Int(dest[i])
          let g = Int(dest[i + 1])
          let b = Int(dest[i + 2])
          let body = b > g && g >= r
          let handle = r > g && g > b
          guard body || handle else { continue }
          let u = Double(x) * 400 / Double(w)
          let v = Double(y) * 400 / Double(w)
          if protectFace && abs(u - 299) + abs(v - 92) < 41 { continue }
          let chroma = abs(r - b)
          if (body && shell != Finish.blue)
            || (handle && grip != Finish.orange && (g - b) * 10 < chroma * 7)
          {
            let rgb = body ? shell : grip
            let strength = min(255, chroma * 7)
            for c in 0..<3 {
              let channel = (rgb >> (16 - 8 * c)) & 255
              let target = min(r, b) + (channel * chroma + 127) / 255
              let base = Int(dest[i + c])
              dest[i + c] = UInt8(base + (target - base) * strength / 255)
            }
          }
          guard let theme, dest[i + 3] > 12, chroma > 15 else { continue }
          let weight: Int
          if let weights {
            weight = Int(weights[i / 4])
          } else if theme.pattern == .camo {
            weight = Camouflage.weight(u, v)
          } else {
            weight = blend(theme.pattern, Int(u), Int(v))
          }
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
