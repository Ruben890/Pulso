import SwiftUI

struct RearControls: View {
  let pad: Pad
  let angle: Angle
  let model: Glyph
  var focus: Int? = nil
  var pressed = 0

  var body: some View {
    if model == pad.defaultGlyph {
      PositionedControls(pad: pad, angle: angle, focus: focus, pressed: pressed)
    }
  }
}

private struct PositionedControls: View {
  let pad: Pad
  let angle: Angle
  let focus: Int?
  let pressed: Int
  @AppStorage private var positions: Data

  init(pad: Pad, angle: Angle, focus: Int?, pressed: Int) {
    self.pad = pad
    self.angle = angle
    self.focus = focus
    self.pressed = pressed
    _positions = AppStorage(wrappedValue: Data(), pad.artworkPrefix + ArtworkField.positions)
  }

  var body: some View {
    let placements = ControlPlacement.read(positions)
    let standard =
      angle == .back
      ? pad.rearControls.filter { control in
        !placements.contains { $0.id == control.input }
      } : []
    let custom = placements.filter { $0.angle == angle }.map {
      AuxiliaryControl($0.label, $0.x, $0.y, input: $0.id)
    }
    if !standard.isEmpty || !custom.isEmpty {
      GeometryReader { proxy in
        ForEach(standard + custom, id: \.identity) { control in
          badge(for: control, size: proxy.size)
        }
      }.allowsHitTesting(false)
    }
  }

  private func badge(for control: AuxiliaryControl, size: CGSize) -> some View {
    let active = isActive(control.input)
    let fontSize: CGFloat = max(10, size.width * 0.027)
    let fill: Color = active ? .mint : .black.opacity(0.8)
    return Text(control.id)
      .font(.system(size: fontSize, weight: .semibold, design: .rounded))
      .foregroundStyle(active ? Color.black : Color.white)
      .padding(.horizontal, 8).padding(.vertical, 5)
      .background(fill, in: Capsule())
      .overlay(Capsule().stroke(Color.white.opacity(0.45)))
      .position(x: size.width * control.x, y: size.height * control.y)
  }

  private func isActive(_ input: Int?) -> Bool {
    guard let input else { return false }
    return focus == input || (pressed & (1 << input)) != 0
  }
}
