import SwiftUI

struct RearControlPreview: View {
  let pad: Pad
  @ObservedObject var lab: LabSession
  @State private var showing = false

  var body: some View {
    Button {
      showing = true
    } label: {
      Image(systemName: "gamecontroller")
    }
    .buttonStyle(.borderless).help(localized("Controles traseros"))
    .accessibilityLabel(localized("Controles traseros"))
    .popover(isPresented: $showing) {
      VStack(alignment: .leading, spacing: 10) {
        Text(localized("Controles traseros")).font(.headline)
        if let image = pad.defaultGlyph.reference(.back) {
          Image(nsImage: image).resizable().scaledToFit().overlay {
            RearControls(
              pad: pad, angle: .back, model: pad.defaultGlyph,
              pressed: lab.active ? lab.sample?.buttons ?? 0 : 0)
          }
        }
        Text(
          localized(
            "Si el mando repite otro botón internamente, Pulso solo recibe la señal original.")
        ).foregroundStyle(.secondary)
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
