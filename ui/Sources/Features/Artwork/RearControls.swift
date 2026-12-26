import SwiftUI

struct RearControls: View {
  let pad: Pad
  let angle: Angle
  let model: Glyph
  var focus: Int? = nil
  var pressed = 0

  var body: some View {
    if angle == .back && model == pad.defaultGlyph {
      GeometryReader { proxy in
        ForEach(pad.rearControls) { control in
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
