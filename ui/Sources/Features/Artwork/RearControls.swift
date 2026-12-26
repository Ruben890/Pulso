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
    _positions = AppStorage(wrappedValue: Data(), pad.artworkPrefix + "positions")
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
          let active = control.input.map { focus == $0 || pressed & (1 << $0) != 0 } ?? false
          Text(control.id).font(
            .system(size: max(10, proxy.size.width * 0.027), weight: .semibold, design: .rounded)
          )
          .foregroundStyle(active ? Color.black : .white)
          .padding(.horizontal, 8).padding(.vertical, 5)
          .background(active ? Color.mint : Color.black.opacity(0.8), in: Capsule())
          .overlay(Capsule().stroke(Color.white.opacity(0.45)))
          .position(x: proxy.size.width * control.x, y: proxy.size.height * control.y)
        }
      }.allowsHitTesting(false)
    }
  }
}
