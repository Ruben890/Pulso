import SwiftUI

struct Launcher: View {
  @EnvironmentObject var hub: Hub

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 16) {
        HStack {
          Text(localized("Control por aplicación")).font(.title.bold())
          HelpIcon(.launcher)
        }
        if hub.temporaryActive {
          AppList(apps: hub.apps)
          Button(localized("Abrir sin añadir…")) { hub.apps.choose(save: false) }
            .disabled(hub.saving)
        } else {
          Text(
            localized(
              "Activa Control por aplicación en Ajustes cuando el HID virtual esté detenido."))
        }
      }.padding(24)
    }.frame(minWidth: 550, minHeight: 390)
  }
}
