import GameController
import SwiftUI

struct FeedbackControls: View {
  @EnvironmentObject private var hub: Hub
  @StateObject private var feedback = NativeFeedback()
  @State private var open = false
  let pad: Pad

  var body: some View {
    if let device = NativeGamepadReader.match(pad, devices: hub.detected),
      device.light != nil || device.extendedGamepad is GCDualSenseGamepad
    {
      Button {
        open = true
      } label: {
        Image(systemName: "lightbulb")
      }
      .help(localized("Luz y resistencia"))
      .accessibilityLabel(localized("Luz y resistencia"))
      .popover(isPresented: $open) {
        VStack(alignment: .leading, spacing: 12) {
          Text(localized("Luz y resistencia")).font(.headline)
          Text(localized("Prueba de 750 ms. Suelta los gatillos antes de empezar."))
            .fixedSize(horizontal: false, vertical: true)
          if feedback.playing {
            Button(localized("Detener")) { feedback.stop() }.buttonStyle(.borderedProminent)
          } else {
            if device.light != nil {
              Button(localized("Probar luz")) { feedback.preview(.light, device: device) }
            }
            if device.extendedGamepad is GCDualSenseGamepad {
              HStack {
                Button(localized("Gatillo izquierdo")) { feedback.preview(.left, device: device) }
                Button(localized("Gatillo derecho")) { feedback.preview(.right, device: device) }
              }
            }
          }
          if feedback.failed {
            Text(localized("Comprueba la conexión y suelta los gatillos.")).foregroundStyle(.orange)
          }
        }.padding().frame(width: 330)
          .onDisappear { feedback.stop() }
      }.onDisappear { feedback.stop() }
    }
  }
}
