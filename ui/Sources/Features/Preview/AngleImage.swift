import SwiftUI

struct AngleImage: View {
  let pad: Pad
  let angle: Angle
  let focus: Int
  @AppStorage private var glyph: String

  @AppStorage var shell: Int
  @AppStorage var grip: Int
  @AppStorage var theme: Data
  let store: AppearanceStore

  init(pad: Pad, angle: Angle, focus: Int) {
    self.pad = pad
    self.angle = angle
    self.focus = focus
    let location = AppearanceStore(pad: pad, angle: angle)
    store = location
    _theme = AppStorage(wrappedValue: location.data, location.prefix + ArtworkField.theme.rawValue)
    _shell = AppStorage(wrappedValue: location.shell, location.prefix + ArtworkField.shell.rawValue)
    _grip = AppStorage(wrappedValue: location.grip, location.prefix + ArtworkField.grip.rawValue)
    _glyph = AppStorage(
      wrappedValue: pad.defaultGlyph.rawValue,
      location.prefix + ArtworkField.icon.rawValue)

  }

  var body: some View {
    let selected = Glyph(rawValue: glyph) ?? pad.defaultGlyph
    let image = selected.reference(
      angle, shell: shell, grip: grip, theme: try? ControllerTheme.decode(theme))
    let labels = selected.buttons
    let markers = selected.shoulderMarkers
    VStack(spacing: 6) {
      ZStack {
        if let image {
          Image(nsImage: image).resizable().scaledToFit().overlay {
            RearControls(pad: pad, angle: angle, model: selected, focus: focus)
            GeometryReader { g in
              if angle == .front, let marker = selected.frontMarkers[focus] {
                let size = g.size.width * marker.diameter
                Circle().stroke(.mint, lineWidth: max(1.5, min(3, g.size.width / 150)))
                  .frame(width: size, height: size).shadow(color: .black.opacity(0.5), radius: 2)
                  .position(x: g.size.width * marker.center.x, y: g.size.height * marker.center.y)
              } else if angle == .top && markers.count == 2 && labels.count > 5 {
                ForEach([4, 5], id: \.self) { i in
                  Text(labels[i].name).font(
                    .system(size: max(11, g.size.width * 0.03), weight: .bold, design: .rounded)
                  ).foregroundStyle(focus == i ? .black : .white).padding(.horizontal, 9).padding(
                    .vertical, 3
                  ).background(focus == i ? Color.mint : Color.black.opacity(0.55), in: Capsule())
                    .position(
                      x: g.size.width * markers[i - 4].x, y: g.size.height * markers[i - 4].y)
                }
              }
            }.allowsHitTesting(false)
          }
        } else {
          Art(pad, angle: angle)
        }
      }.frame(maxWidth: .infinity, maxHeight: .infinity)
      Text(hint(selected, selected == pad.defaultGlyph)).font(.caption).foregroundStyle(.secondary)
        .multilineTextAlignment(.center).frame(height: 30)
    }
  }

  func hint(_ selected: Glyph, _ hasImage: Bool) -> String {
    if !hasImage {
      return localized(PreviewMessage.referenceViewText) + selected.label
    }
    if angle == .side { return localized(PreviewMessage.sideView) }
    if angle == .back { return localized(PreviewMessage.rearView) }
    let setup = selected.buttons
    if angle == .top && setup.count > 5 {
      return setup[4].name + localized(PreviewMessage.andSeparatorText) + setup[5].name
        + localized(PreviewMessage.shoulderButtons)
    }
    if setup.indices.contains(focus) { return setup[focus].name }
    return localized(PreviewMessage.frontView)
  }
}
