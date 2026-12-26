import SwiftUI

struct Panel: View {
  @EnvironmentObject var hub: Hub

  let open: (Screen) -> Void

  var body: some View {
    VStack(spacing: 12) {
      HStack {
        Text("Pulso").font(.headline)
        if hub.pads.count > 1 {
          Text(localized("MANDOS · %ld", hub.pads.count)).font(.caption.weight(.medium))
            .foregroundStyle(.secondary)
        }
        Spacer()
        Button {
          hub.showingBluetooth = true
          open(.library)
        } label: {
          Label("Bluetooth", systemImage: "antenna.radiowaves.left.and.right")
        }.buttonStyle(.plain)

        Button {
          hub.lab.stop()
          hub.stop()
          NSApp.terminate(nil)
        } label: {
          Image(systemName: "power")
        }.buttonStyle(.plain).help(localized("Salir de Pulso"))
      }
      if hub.active {
        if hub.pads.count > 1 {
          ControllerGrid()
        } else {
          Art(hub.pad).id(hub.pad.id).frame(height: 98)
          Text(hub.pad.title).font(.title2.bold()).lineLimit(1)
          HStack(spacing: 6) {
            Circle().fill(.green).frame(width: 8, height: 8)
            Text(hub.status).foregroundStyle(.secondary)
          }
        }
        HStack {
          Button {
            hub.showLab()
          } label: {
            Label(localized("Probar"), systemImage: "waveform.path.ecg").frame(maxWidth: .infinity)
          }
          Route(
            screen: .editor, title: localized("Configurar"), glyph: "slider.horizontal.3",
            open: open
          )
          .buttonStyle(
            .borderedProminent)
        }.controlSize(.large)
      } else {
        Label(localized("Sin mando conectado"), systemImage: "gamecontroller").foregroundStyle(
          .secondary)
      }
      Divider()
      Route(screen: .library, title: localized("Abrir Pulso"), glyph: "macwindow", open: open)
        .buttonStyle(
          .plain)
    }.padding(16).frame(width: 310)
  }
}
