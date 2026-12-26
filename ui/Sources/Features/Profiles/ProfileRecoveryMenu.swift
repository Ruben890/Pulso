import SwiftUI

struct ProfileRecoveryMenu: View {
  @EnvironmentObject private var hub: Hub
  let pad: Pad
  @State private var options: [ProfileRecovery] = []
  @State private var selection: ProfileRecovery?

  var body: some View {
    VStack(alignment: .leading) {
      if pad.hasPortIdentity {
        Text(localized("USB sin serie · Puerto") + " " + pad.id).font(.caption)
      }
      if !options.isEmpty {
        Menu(localized("Copiar perfil de…")) {
          ForEach(options) { option in
            Button(option.source) { selection = option }
          }
        }.disabled(!hub.canEdit)
      }
    }.onAppear { options = ProfileRecovery.candidates(for: pad, root: Pad.folder) }
      .alert(item: $selection) { option in
        Alert(
          title: Text(option.source),
          message: Text(localized("Se copiará el ajuste activo sin borrar el original.")),
          primaryButton: .default(Text(localized("Copiar y activar"))) {
            guard hub.canEdit, hub.pad.key == pad.key, hub.pad.connection == pad.connection else {
              return
            }
            hub.save(option.settings, profiles: option.copy(into: hub.profiles))
          }, secondaryButton: .cancel(Text(localized("Cancelar"))))
      }
  }
}
