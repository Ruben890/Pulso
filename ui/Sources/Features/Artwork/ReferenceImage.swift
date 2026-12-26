import SwiftUI

extension Glyph {
  private static let references: NSCache<NSString, NSImage> = {
    let cache = NSCache<NSString, NSImage>()
    cache.totalCostLimit = 48_000_000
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
    theme: ControllerTheme? = nil
  ) -> NSImage? {
    let key =
      "\(sheet)-\(angle.suffix)-\(shell)-\(grip)-\(theme?.pattern.rawValue ?? "")-\(theme?.accent ?? "")-\(theme?.opacity ?? 100)"
      as NSString
    if let cached = Self.references.object(forKey: key) { return cached }
    guard let url = Bundle.main.url(forResource: "Views" + sheet, withExtension: "png"),
      let source = CGImageSourceCreateWithURL(url as CFURL, nil),
      let image = CGImageSourceCreateImageAtIndex(source, 0, nil)
    else { return angle == .top ? topImage : nil }
    let width = image.width / 2
    let height = image.height / 2
    let rect = CGRect(
      x: angle == .back || angle == .top ? width : 0,
      y: angle == .side || angle == .top ? height : 0, width: width, height: height)
    guard let section = image.cropping(to: rect) else { return nil }
    var colored = Finish.recolor(
      section, shell: shell, grip: grip, cleanAlpha: self == .one || self == .xbox360)
    if let theme {
      colored = SurfaceRenderer.draw(
        colored, mask: section, theme: theme, protectFace: self == .one && angle == .front)
    }
    if self == .series && angle == .front { colored = SeriesLegends.draw(on: colored) }
    let result = NSImage(cgImage: colored, size: .zero)
    Self.references.setObject(result, forKey: key, cost: width * height * 4)
    return result
  }
}

struct ReferenceImage: View {
  let model: Glyph
  let angle: Angle
  @AppStorage var shell: Int
  @AppStorage var grip: Int
  @AppStorage var theme: Data

  init(pad: Pad, model: Glyph, angle: Angle) {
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
      angle, shell: shell, grip: grip, theme: try? ControllerTheme.decode(theme))
    {
      Image(nsImage: image).resizable().scaledToFit()
    } else {
      Text(localized("Imagen no disponible")).foregroundStyle(.secondary)
    }
  }
}
