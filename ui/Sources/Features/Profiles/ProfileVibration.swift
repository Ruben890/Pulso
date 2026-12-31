import SwiftUI

struct ProfileVibration: View {
  @EnvironmentObject private var hub: Hub
  @State private var showing = false

  var body: some View {
    Button(localized(ProfilesMessage.vibration)) { showing = true }
      .disabled(hub.invalid || hub.saving || !hub.active)
      .sheet(isPresented: $showing) {
        VibrationPanel(
          pad: hub.pad, lab: hub.lab, draft: hub.settings,
          pattern: hub.settings.vibrationPattern ?? VibrationPattern()
        )
        .environmentObject(hub).id(hub.pad.id)
      }
  }
}
