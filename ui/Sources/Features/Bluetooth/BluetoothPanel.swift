import SwiftUI

struct BluetoothPanel: View {
  @EnvironmentObject private var hub: Hub
  @Environment(\.dismiss) private var dismiss
  @StateObject private var radio = RadioModel()
  @State private var disconnecting: PulsoCandidate?

  private var connected: [Pad] { hub.detected.filter(\.isBluetooth) }

  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      HStack {
        Label(localized("Mandos Bluetooth"), systemImage: "gamecontroller").font(.title2.bold())
        Spacer()
        if radio.state == .searching { ProgressView().controlSize(.small) }
        Button(localized("Buscar")) { radio.search() }.disabled(radio.state != .ready)
      }
      Text(radio.status).foregroundStyle(.secondary)
      ScrollView {
        VStack(alignment: .leading, spacing: 12) {
          Text(localized("Conectados a macOS")).font(.headline)
          if connected.isEmpty {
            Text(localized("No hay mandos Bluetooth conectados.")).foregroundStyle(.secondary)
          }
          ForEach(connected) { pad in
            HStack {
              VStack(alignment: .leading) {
                Text(pad.title).fontWeight(.medium)
                Text(pad.bluetoothSummary).font(.caption).foregroundStyle(.secondary)
                if let level = pad.batteryLevel {
                  Text(localized("Batería · %ld %%", level)).foregroundStyle(
                    level <= 15 ? Color.orange : .secondary)
                }
              }
              Spacer()
              if hub.membership.contains(pad) {
                Button(localized("Probar")) {
                  hub.select(pad.id)
                  dismiss()
                  hub.showLab()
                }
              } else {
                Button(localized("Añadir")) {
                  hub.register(pad, name: pad.title)
                  if hub.membership.contains(pad) { dismiss() }
                }.buttonStyle(.borderedProminent)
              }
            }
          }
          if radio.active {
            Divider()
            Text(localized("Enlazados y cercanos")).font(.headline)
            ForEach(radio.devices, id: \.identifier) { device in
              HStack {
                VStack(alignment: .leading) {
                  Text(device.name.isEmpty ? localized("Mando Bluetooth") : device.name)
                  Text(device.connectionLabel).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                if device.connected && !device.lowEnergy {
                  Button(localized("Desconectar")) { disconnecting = device }.disabled(radio.busy)
                } else {
                  Button(localized("Gestionar en macOS")) { radio.settings() }
                }
              }
            }
          }
          if !radio.message.isEmpty { Text(radio.message) }
          if !hub.error.isEmpty { Text(hub.error).foregroundStyle(.red) }
        }.frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 4)
      }.frame(height: 235)
      Divider()
      Text(
        localized(
          "Para desvincular un mando del Mac, abre Bluetooth y elige Olvidar este dispositivo. Los perfiles de Pulso se conservan."
        )
      ).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
      HStack {
        Button(localized("Ajustes de Bluetooth")) { radio.settings() }
        Spacer()
        Button(localized("Cerrar")) { dismiss() }.keyboardShortcut(.cancelAction)
      }
    }.padding(22).frame(width: 540)
      .onAppear {
        radio.start()
        Task { await hub.refresh() }
      }
      .onDisappear { radio.stop() }
      .alert(
        localized("¿Desconectar el mando?"),
        isPresented: Binding(
          get: { disconnecting != nil }, set: { if !$0 { disconnecting = nil } }),
        presenting: disconnecting
      ) { device in
        Button(localized("Cancelar"), role: .cancel) {}
        Button(localized("Desconectar"), role: .destructive) { radio.disconnect(device) }
      } message: { device in
        Text(device.name)
      }
  }
}

extension PulsoCandidate {
  fileprivate var connectionLabel: String {
    if lowEnergy { return localized("Bluetooth LE · posible mando") }
    if connected { return localized("Bluetooth clásico · conectado") }
    if paired { return localized("Enlazado · sin conexión") }
    return localized("Pendiente de enlace")
  }
}
