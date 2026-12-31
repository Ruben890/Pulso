import SwiftUI

struct ProfileRecoveryMenu: View {
  @EnvironmentObject private var hub: Hub
  let pad: Pad
  @State private var options: [ProfileRecovery] = []
  @State private var selection: ProfileRecovery?

  var body: some View {
    VStack(alignment: .leading) {
      if pad.hasPortIdentity {
        Text(localized(ProfilesMessage.usbWithoutSerialPort) + " " + pad.id).font(.caption)
      }
      if !options.isEmpty {
        Menu(localized(ProfilesMessage.copyProfileFrom)) {
          ForEach(options) { option in
            Button(option.source) { selection = option }
          }
        }.disabled(!hub.canEdit)
      }
    }.onAppear { options = ProfileRecovery.candidates(for: pad, root: Pad.folder) }
      .alert(item: $selection) { option in
        Alert(
          title: Text(option.source),
          message: Text(localized(ProfilesMessage.copySettingsHint)),
          primaryButton: .default(Text(localized(ProfilesMessage.copyAndActivate))) {
            guard hub.canEdit, hub.pad.key == pad.key, hub.pad.connection == pad.connection else {
              return
            }
            hub.save(option.settings, profiles: option.copy(into: hub.profiles))
          }, secondaryButton: .cancel(Text(localized(CommonMessage.cancel))))
      }
  }
}
