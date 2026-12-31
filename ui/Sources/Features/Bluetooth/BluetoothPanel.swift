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
        Label(
          localized(BluetoothMessage.bluetoothControllers),
          systemImage: SystemSymbol.gamecontroller.rawValue
        ).font(
          .title2.bold())
        Spacer()
        if radio.state == .searching { ProgressView().controlSize(.small) }
        Button(localized(BluetoothMessage.search)) { radio.search() }.disabled(
          radio.state != .ready)
      }
      Text(radio.status).foregroundStyle(.secondary)
      ScrollView {
        VStack(alignment: .leading, spacing: 12) {
          Text(localized(BluetoothMessage.connectedToMacos)).font(.headline)
          if connected.isEmpty {
            Text(localized(BluetoothMessage.noBluetoothControllersConnected)).foregroundStyle(
              .secondary)
          }
          ForEach(connected) { pad in
            HStack {
              VStack(alignment: .leading) {
                Text(pad.title).fontWeight(.medium)
                Text(pad.bluetoothSummary).font(.caption).foregroundStyle(.secondary)
                if let level = hub.batteryLevel(for: pad) {
                  Text(localized(BluetoothMessage.battery, level)).foregroundStyle(
                    level <= 15 ? Color.orange : .secondary)
                }
              }
              Spacer()
              DisconnectButton(pad: pad)
              Button(localized(CommonMessage.test)) {
                hub.select(pad.id)
                dismiss()
                hub.showLab()
              }.disabled(hub.saving)
            }
          }
          if radio.active {
            Divider()
            Text(localized(BluetoothMessage.pairedAndNearby)).font(.headline)
            ForEach(radio.devices, id: \.identifier) { device in
              HStack {
                VStack(alignment: .leading) {
                  Text(
                    device.name.isEmpty ? localized(CommonMessage.bluetoothController) : device.name
                  )
                  Text(device.connectionLabel).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                if device.connected && !device.lowEnergy {
                  Button(localized(BluetoothMessage.disconnect)) { disconnecting = device }
                    .disabled(radio.busy)
                } else {
                  Button(localized(BluetoothMessage.manageInMacos)) { radio.settings() }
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
          BluetoothMessage.toUnpairAControllerFromYourMac
        )
      ).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
      HStack {
        Button(localized(CommonMessage.bluetoothSettings)) { radio.settings() }
        Spacer()
        Button(localized(CommonMessage.close)) { dismiss() }.keyboardShortcut(.cancelAction)
      }
    }.padding(22).frame(width: 540)
      .onAppear {
        radio.start()
        Task { await hub.refresh() }
      }
      .onDisappear { radio.stop() }
      .alert(
        localized(BluetoothMessage.disconnectTheControllerQuestion),
        isPresented: Binding(
          get: { disconnecting != nil }, set: { if !$0 { disconnecting = nil } }),
        presenting: disconnecting
      ) { device in
        Button(localized(CommonMessage.cancel), role: .cancel) {}
        Button(localized(BluetoothMessage.disconnect), role: .destructive) {
          radio.disconnect(device)
        }
      } message: { device in
        Text(device.name)
      }
  }
}

extension PulsoCandidate {
  fileprivate var connectionLabel: String {
    if lowEnergy { return localized(BluetoothMessage.bluetoothLePossibleController) }
    if connected { return localized(BluetoothMessage.classicBluetoothConnected) }
    if paired { return localized(BluetoothMessage.pairedDisconnected) }
    return localized(BluetoothMessage.notPaired)
  }
}
