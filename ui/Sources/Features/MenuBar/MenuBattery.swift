import SwiftUI

struct MenuBattery: View {
  let pad: Pad

  var body: some View {
    ControllerBattery(pad: pad, compact: true)
      .font(.callout.weight(.semibold)).fixedSize()
      .padding(.horizontal, 7).padding(.vertical, 3)
      .background(Color.primary.opacity(0.08), in: Capsule())
  }
}
