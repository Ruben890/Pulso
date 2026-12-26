import SwiftUI

struct Customize: View {
  let pad: Pad
  private let demo = CommandLine.arguments.contains("--sample")
  @State private var angle = Angle.front

  private static let sample = Pad(
    id: "sample", vid: -1, pid: -1, approved: 0, product: localized("Mando de prueba"),
    serial: nil, leftYToRightXPermille: nil, protocol: .gamepad)

  var body: some View {
    let device = demo ? Self.sample : pad
    HStack(spacing: 0) {
      VStack(spacing: 20) {
        HStack {
          Text(device.title).font(.title.bold()).lineLimit(1)
          Spacer()
          if !demo {
            Label(localized("Guardado automático"), systemImage: "checkmark.circle")
              .foregroundStyle(.secondary)
          }
        }
        Picker(localized("Vista"), selection: $angle) {
          ForEach(Angle.allCases, id: \.self) { Text(localized($0.rawValue)) }
        }.labelsHidden().pickerStyle(.segmented).frame(maxWidth: 410)
        Art(device, angle: angle).id(angle).frame(maxWidth: .infinity, maxHeight: .infinity)
        Label(
          demo
            ? localized("Perfil de prueba · Sin conexión USB")
            : localized("Los cambios se guardan solo en este mando."),
          systemImage: demo ? "testtube.2" : "checkmark.circle"
        ).foregroundStyle(.secondary)
      }.padding(26)
      Divider()
      ScrollView {
        VStack(alignment: .leading, spacing: 14) {
          Text(localized("Personalizar mando")).font(.title2.bold())
          Text(localized("Imagen · ") + localized(angle.rawValue)).font(.headline)
          Art(device, editor: true, angle: angle)
        }.padding(20).frame(maxWidth: .infinity, alignment: .leading)
      }.frame(width: 350).background(.regularMaterial)
    }.id(device.id).frame(minWidth: 820, minHeight: 520)
  }
}
