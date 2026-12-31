import SwiftUI

struct ControllerAppearance: View {
  @EnvironmentObject private var hub: Hub
  private let sample = LaunchOptions.current.sample

  var body: some View {
    if hub.active || sample {
      Customize(pad: hub.pad).id(hub.pad.registrationKey)
    } else {
      ContentUnavailableView(
        localized(CommonMessage.noControllers), systemImage: SystemSymbol.gamecontroller.rawValue,
        description: Text(localized(ArtworkMessage.connectToCustomize))
      )
      .frame(minWidth: 600, minHeight: 400)
    }
  }
}
