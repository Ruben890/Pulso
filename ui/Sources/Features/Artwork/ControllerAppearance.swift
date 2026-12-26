import SwiftUI

struct ControllerAppearance: View {
  @EnvironmentObject private var hub: Hub
  private let sample = CommandLine.arguments.contains("--sample")

  var body: some View {
    if hub.active || sample {
      Customize(pad: hub.pad).id(hub.pad.registrationKey)
    } else {
      ContentUnavailableView(
        localized("Sin mandos"), systemImage: "gamecontroller",
        description: Text(localized("Conecta un mando para personalizarlo."))
      )
      .frame(minWidth: 600, minHeight: 400)
    }
  }
}
