import SwiftUI

struct RearControlPreview: View {
  let pad: Pad
  @ObservedObject var lab: LabSession
  @State private var draft: ControlPlacement?
  @State private var angle = Angle.back
  @State private var showing = false

  var body: some View {
    Button {
      showing = true
    } label: {
      Image(systemName: SystemSymbol.gamecontroller.rawValue)
    }
    .buttonStyle(.borderless).help(localized(LabMessage.rearControls))
    .accessibilityLabel(localized(LabMessage.rearControls))
    .popover(isPresented: $showing) {
      VStack(alignment: .leading, spacing: 10) {
        Text(localized(LabMessage.rearControls)).font(.headline)
        Picker(localized(CommonMessage.view), selection: $angle) {
          ForEach(Angle.allCases, id: \.self) { Text(localized($0.rawValue)).tag($0) }
        }.pickerStyle(.segmented).labelsHidden()
        if let image = pad.defaultGlyph.reference(angle) {
          Image(nsImage: image).resizable().scaledToFit().overlay {
            RearControls(
              pad: pad, angle: angle, model: pad.defaultGlyph,
              pressed: lab.active ? lab.sample?.buttons ?? 0 : 0)
            if let draft {
              GeometryReader { proxy in
                Text(String(draft.label.prefix(8))).font(.caption.bold()).padding(5)
                  .background(.mint, in: Capsule()).foregroundStyle(.black)
                  .position(x: proxy.size.width * draft.x, y: proxy.size.height * draft.y)
              }
            }
          }
        }
        Text(
          localized(LabMessage.ifTheControllerMirrorsAnotherButtonInternally)
        ).foregroundStyle(.secondary)
        PlacementEditor(pad: pad, observed: lab.coverage.buttons, angle: $angle, draft: $draft)
        ForEach(pad.rearControls) { control in
          if let index = control.input {
            Text(
              control.id + " · " + pad.inputTitle(index, legends: []) + " · #" + String(index + 1))
          }
        }
      }.padding().frame(width: 340)
    }
  }
}
