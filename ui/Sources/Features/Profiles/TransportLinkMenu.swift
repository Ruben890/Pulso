import SwiftUI

struct TransportLinkMenu: View {
  @EnvironmentObject private var hub: Hub
  let pad: Pad

  var body: some View {
    let choices = hub.membership.wirelessKeys(for: pad)
    VStack(alignment: .leading, spacing: 4) {
      Menu(localized(ProfilesMessage.bluetoothProfileOverUsb)) {
        ForEach(choices, id: \.self) { key in
          let name =
            AppPreferences.standard.alias(for: key)
            ?? key.components(separatedBy: ProfilePath.wirelessSeparator).first ?? pad.detectedTitle
          Button {
            AppPreferences.standard.setLink(key, for: pad)
            hub.select(pad.id)
            Task { await hub.refresh() }
          } label: {
            let title = name + " · " + String(key.suffix(6))
            if key == pad.linkedKey() {
              Label(title, systemImage: SystemSymbol.checkmark.rawValue)
            } else {
              Text(title)
            }
          }.disabled(hub.detected.contains { $0.id != pad.id && $0.sharedKey == key })
        }
        Button(localized(ProfilesMessage.useSeparateUsbProfile)) {
          AppPreferences.standard.setLink("", for: pad)
          hub.select(pad.id)
          Task { await hub.refresh() }
        }
        Button(localized(ProfilesMessage.pairInBluetooth)) { RadioModel.openSettings() }
      }
      Text(
        localized(
          ProfilesMessage.chooseTheSameControllerIfNoSerial
        )
      )
      .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
    }
  }
}
