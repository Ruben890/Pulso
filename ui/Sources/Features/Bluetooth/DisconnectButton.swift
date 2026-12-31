import SwiftUI

struct DisconnectButton: View {
  @EnvironmentObject private var hub: Hub
  let pad: Pad
  @State private var confirming = false
  @State private var working = false
  @State private var fallback = false

  var body: some View {
    Button(localized(BluetoothMessage.disconnect)) { confirming = true }
      .disabled(working || hub.saving)
      .alert(localized(BluetoothMessage.disconnectTheControllerQuestion), isPresented: $confirming)
    {
      Button(localized(CommonMessage.cancel), role: .cancel) {}
      Button(localized(BluetoothMessage.disconnect)) { disconnect() }
    } message: {
      Text(pad.title + "\n" + localized(BluetoothMessage.theControllerWillStayPairedAndKeep))
    }
      .alert(
        localized(BluetoothMessage.disconnectTheControllerInBluetoothSettings),
        isPresented: $fallback
      ) {
        Button(localized(CommonMessage.cancel), role: .cancel) {}
        Button(localized(CommonMessage.bluetoothSettings)) { RadioModel.openSettings() }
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
