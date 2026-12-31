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
        Image(systemName: SystemSymbol.lightbulb.rawValue)
      }
      .help(localized(LabMessage.lightAndResistance))
      .accessibilityLabel(localized(LabMessage.lightAndResistance))
      .popover(isPresented: $open) {
        VStack(alignment: .leading, spacing: 12) {
          Text(localized(LabMessage.lightAndResistance)).font(.headline)
          Text(localized(LabMessage.value750MsTestReleaseBothTriggersBefore))
            .fixedSize(horizontal: false, vertical: true)
          if feedback.playing {
            Button(localized(CommonMessage.stop)) { feedback.stop() }.buttonStyle(
              .borderedProminent)
          } else {
            if device.light != nil {
              Button(localized(LabMessage.testLight)) { feedback.preview(.light, device: device) }
            }
            if device.extendedGamepad is GCDualSenseGamepad {
              HStack {
                Button(localized(LabMessage.leftTrigger)) {
                  feedback.preview(.left, device: device)
                }
                Button(localized(LabMessage.rightTrigger)) {
                  feedback.preview(.right, device: device)
                }
              }
            }
          }
          if feedback.failed {
            Text(localized(LabMessage.checkTheConnectionAndReleaseBothTriggers)).foregroundStyle(
              .orange)
          }
        }.padding().frame(width: 330)
          .onDisappear { feedback.stop() }
      }.onDisappear { feedback.stop() }
    }
  }
}
