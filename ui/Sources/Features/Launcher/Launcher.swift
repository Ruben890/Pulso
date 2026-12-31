import SwiftUI

struct Launcher: View {
  @EnvironmentObject var hub: Hub

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 16) {
        HStack {
          Text(localized(CommonMessage.perAppControl)).font(.title.bold())
          HelpIcon(.launcher)
        }
        if hub.temporaryActive {
          AppList(apps: hub.apps)
          Button(localized(LauncherMessage.openWithoutAdding)) { hub.apps.choose(save: false) }
            .disabled(hub.saving)
        } else {
          Text(
            localized(LauncherMessage.turnOnPerAppControlInSettings))
        }
      }.padding(24)
    }.frame(minWidth: 550, minHeight: 390)
  }
}
