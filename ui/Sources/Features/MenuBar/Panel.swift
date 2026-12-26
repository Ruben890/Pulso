import SwiftUI

struct Panel: View {
  @EnvironmentObject var hub: Hub

  var body: some View {
    VStack(spacing: 12) {
      HStack {
        Text("Pulso").font(.headline)
        Spacer()
        Button {
          hub.lab.stop()
          hub.stop()
          NSApp.terminate(nil)
        } label: {
          Image(systemName: "power")
        }.buttonStyle(.plain).help(localized("Salir de Pulso"))
      }
      if hub.active {
        Art(hub.pad).id(hub.pad.id).frame(height: 98)
        Text(hub.pad.title).font(.title2.bold()).lineLimit(1)
        HStack(spacing: 6) {
          Circle().fill(.green).frame(width: 8, height: 8)
          Text(hub.status).foregroundStyle(.secondary)
        }
        HStack {
          Button {
            hub.showLab()
          } label: {
            Label(localized("Probar"), systemImage: "waveform.path.ecg").frame(maxWidth: .infinity)
          }
          Route(screen: .editor, title: localized("Configurar"), glyph: "slider.horizontal.3")
            .buttonStyle(
              .borderedProminent)
        }.controlSize(.large)
      } else {
        Label(localized("Sin mando conectado"), systemImage: "gamecontroller").foregroundStyle(
          .secondary)
      }
      Divider()
      Route(screen: .library, title: localized("Abrir Pulso"), glyph: "macwindow").buttonStyle(
        .plain)
    }.padding(16).frame(width: 310)
  }
}
