import SwiftUI

struct DisconnectButton: View {
  @EnvironmentObject private var hub: Hub
  let pad: Pad
  @State private var confirming = false
  @State private var working = false
  @State private var fallback = false

  var body: some View {
    Button(localized("Desconectar")) { confirming = true }
      .disabled(working || hub.saving)
      .alert(localized("¿Desconectar el mando?"), isPresented: $confirming) {
        Button(localized("Cancelar"), role: .cancel) {}
        Button(localized("Desconectar")) { disconnect() }
      } message: {
        Text(pad.title + "\n" + localized("El mando seguirá vinculado y conservará sus perfiles."))
      }
      .alert(localized("Desconecta el mando en Ajustes de Bluetooth."), isPresented: $fallback) {
        Button(localized("Cancelar"), role: .cancel) {}
        Button(localized("Ajustes de Bluetooth")) { RadioModel.openSettings() }
      }
  }

  private func disconnect() {
    guard let token = pad.connection, let registry = UInt64(token),
      hub.detected.contains(where: { $0.id == pad.id && $0.isBluetooth })
    else {
      fallback = true
      return
    }
    let id = pad.id
    working = true
    PulsoControllerLink.disconnectRegistry(registry) { accepted in
      Task { @MainActor in
        defer { working = false }
        for _ in 0..<(accepted ? 4 : 1) {
          try? await Task.sleep(for: .milliseconds(500))
          await hub.refresh()
          if !hub.detected.contains(where: { $0.id == id }) { return }
        }
        fallback = true
      }
    }
  }
}
