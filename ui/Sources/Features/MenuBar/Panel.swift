import SwiftUI

struct Panel: View {
  @EnvironmentObject var hub: Hub

  let open: (Screen) -> Void

  var body: some View {
    VStack(spacing: 12) {
      HStack(spacing: 12) {
        Text("Pulso").font(.headline)
        if hub.pads.count > 1 {
          Text(localized("MANDOS · %ld", hub.pads.count)).font(.caption.weight(.medium))
            .foregroundStyle(.secondary)
        }
        Spacer(minLength: 8)
        Button {
          hub.addingController = true
          open(.library)
        } label: {
          Label(localized("Añadir mando"), systemImage: "plus")
        }.buttonStyle(.plain)

        Button {
          hub.lab.stop()
          hub.stop()
          NSApp.terminate(nil)
        } label: {
          Image(systemName: "power").frame(width: 22, height: 22).contentShape(Rectangle())
        }.buttonStyle(.plain).help(localized("Salir de Pulso"))
      }
      if hub.active {
        if hub.pads.count > 1 {
          ControllerGrid()
        } else {
          Art(hub.pad).id(hub.pad.id).frame(height: 98)
          Text(hub.pad.title).font(.title2.bold()).lineLimit(2).multilineTextAlignment(.center)
            .help(hub.pad.title)
          HStack(spacing: 6) {
            Circle().fill(.green).frame(width: 8, height: 8)
            Text(hub.status).foregroundStyle(.secondary)
            if !hub.pad.isOffline && (hub.pad.isBluetooth || hub.batteryLevel(for: hub.pad) != nil)
            {
              MenuBattery(pad: hub.pad)
            }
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
        }.controlSize(.large).disabled(hub.pad.isOffline)
      } else {
        Label(localized("Sin mando conectado"), systemImage: "gamecontroller").foregroundStyle(
          .secondary)
      }
      Divider()
      Route(screen: .library, title: localized("Abrir Pulso"), glyph: "macwindow", open: open)
        .buttonStyle(
          .plain)
    }.padding(16).frame(width: 384).fixedSize(horizontal: false, vertical: true)
  }
}
