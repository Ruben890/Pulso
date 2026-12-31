import SwiftUI

struct HomeControllers: View {
  @EnvironmentObject private var hub: Hub
  @State private var details: Pad?

  private var rows: [Pad] {
    hub.pads.filter { $0.id != hub.pad.id } + hub.available + hub.remembered
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack {
        Text(localized(LibraryMessage.myControllers)).font(.title2.bold())
        Text(String(hub.detected.count + hub.remembered.count)).font(.callout.monospacedDigit())
          .foregroundStyle(
            .secondary)
        Spacer()
        AddControllerButton { hub.addingController = true }
      }
      if !rows.isEmpty {
        VStack(spacing: 0) {
          ForEach(rows) { device in
            if device.id != rows.first?.id { Divider().padding(.leading, 89) }
            HStack(spacing: 14) {
              Art(device, compact: true).frame(width: 60, height: 44)
                .saturation(device.isOffline ? 0.35 : 1)
              VStack(alignment: .leading, spacing: 5) {
                Text(hub.listTitle(device)).font(.headline).lineLimit(1).help(device.title)
                HStack(spacing: 6) {
                  Circle().fill(device.isOffline ? Color.secondary : .green).frame(
                    width: 7, height: 7)
                  Text(
                    device.isOffline
                      ? localized(CommonMessage.disconnected) : localized(LibraryMessage.connected))
                  Text("·")
                  Text(device.isBluetooth ? DisplayFormat.bluetooth : DisplayFormat.usb)
                  if !device.isOffline {
                    ControllerBattery(pad: device, compact: true)
                  }
                }.foregroundStyle(.secondary).font(.callout)
              }
              Spacer()
              if device.isOffline {
                Button(localized(LibraryMessage.connect)) { RadioModel.openSettings() }
                  .help(localized(LibraryMessage.openBluetoothInSystemSettingsToConnect))
              } else {
                if hub.membership.contains(device) {
                  if device.isBluetooth { DisconnectButton(pad: device) }
                  Button(localized(LibraryMessage.select)) { hub.select(device.id) }.disabled(
                    hub.saving)
                } else {
                  Button(localized(CommonMessage.add)) { hub.register(device, name: device.title) }
                }
              }
              Button {
                details = device
              } label: {
                Image(systemName: SystemSymbol.infoCircle.rawValue).font(.title3)
              }.buttonStyle(.plain).foregroundStyle(.secondary).accessibilityLabel(
                localized(LibraryMessage.controllerInformation))
            }.padding(.horizontal, 16).padding(.vertical, 12)
          }
        }.background(.quaternary.opacity(0.45), in: RoundedRectangle(cornerRadius: 15))
      } else if !hub.active {
        Label(
          localized(LibraryMessage.connectAUsbControllerOrFindOne),
          systemImage: SystemSymbol.gamecontroller.rawValue
        )
        .foregroundStyle(.secondary).frame(maxWidth: .infinity, alignment: .leading).padding(20)
        .background(.quaternary.opacity(0.45), in: RoundedRectangle(cornerRadius: 15))
      }
    }.sheet(item: $details) { pad in
      VStack(alignment: .leading, spacing: 12) {
        Text(hub.listTitle(pad)).font(.title2.bold())
        if pad.isOffline {
          Text(localized(CommonMessage.pairedWithThisMacDisconnected))
          Text(
            localized(
              LibraryMessage.turnOnTheControllerIfItDoes
            )
          ).fixedSize(horizontal: false, vertical: true)
        } else if pad.isBluetooth {
          Text(pad.bluetoothSummary)
        } else {
          Text(DisplayFormat.usb)
        }
        HStack {
          if pad.isBluetooth {
            Button(localized(CommonMessage.bluetoothSettings)) { RadioModel.openSettings() }
          }
          Spacer()
          Button(localized(CommonMessage.close)) { details = nil }.keyboardShortcut(.cancelAction)
        }
      }.padding(22).frame(width: 380)
    }
  }
}
