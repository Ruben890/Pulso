import SwiftUI

extension Glyph {
  private static let references: NSCache<NSString, NSImage> = {
    let cache = NSCache<NSString, NSImage>()
    cache.totalCostLimit = 16_000_000
    return cache
  }()

  private var sheet: String {
    switch self {
    case .classic: "Classic"
    case .modern: "Universal"
    case .arrows: "Dpad"
    case .retro: "Switch"
    default: rawValue
    }
  }

  func reference(
    _ angle: Angle, shell: Int = Finish.blue, grip: Int = Finish.orange,
    theme: ControllerTheme? = nil, compact: Bool = false
  ) -> NSImage? {
    let asset = (compact ? "SmallViews" : "Views") + sheet
    let key =
      "\(asset)-\(angle.suffix)-\(shell)-\(grip)-\(theme?.pattern.rawValue ?? "")-\(theme?.accent ?? "")-\(theme?.opacity ?? 100)"
      as NSString
    if let cached = Self.references.object(forKey: key) { return cached }
    let section: CGImage?
    if let joy = JoyArtwork(self) {
      section = joy.render(angle, compact: compact)
    } else {
      section = ArtworkSource.section(asset: asset, angle: angle, compact: compact)
    }
    guard let section
    else { return angle == .top ? topImage : nil }
    var colored = SurfaceRenderer.draw(
      section, shell: shell, grip: grip, theme: theme,
      cleanAlpha: self == .one || self == .xbox360, protectFace: self == .one && angle == .front)
    if self == .series && angle == .front { colored = SeriesLegends.draw(on: colored) }
    let result = NSImage(cgImage: colored, size: .zero)
    Self.references.setObject(result, forKey: key, cost: colored.bytesPerRow * colored.height)
    return result
  }
}

struct ReferenceImage: View {
  let pad: Pad
  let model: Glyph
  let angle: Angle
  let compact: Bool
  @AppStorage var shell: Int
  @AppStorage var grip: Int
  @AppStorage var theme: Data

  init(pad: Pad, model: Glyph, angle: Angle, compact: Bool) {
    self.pad = pad
    self.compact = compact
    self.model = model
    self.angle = angle
    let location = AppearanceStore(pad: pad, angle: angle)
    let prefix = location.prefix
    _theme = AppStorage(wrappedValue: location.data, prefix + "theme")
    _shell = AppStorage(wrappedValue: location.shell, prefix + "shell")
    _grip = AppStorage(wrappedValue: location.grip, prefix + "grip")
  }

  var body: some View {
    if let image = model.reference(
      angle, shell: shell, grip: grip, theme: try? ControllerTheme.decode(theme), compact: compact)
    {
      Image(nsImage: image).resizable().scaledToFit().overlay {
        if !compact { RearControls(pad: pad, angle: angle, model: model) }
      }
    } else {
      Text(localized("Imagen no disponible")).foregroundStyle(.secondary)
    }
  }
}
