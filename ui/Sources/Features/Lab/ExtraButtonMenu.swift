import SwiftUI

struct ExtraButtonMenu: View {
  @EnvironmentObject private var hub: Hub
  let pad: Pad
  let mask: Int

  var body: some View {
    let observed = Settings.observedExtraButtons(mask)
    if observed.count > 1 || hub.settings.extraButtons != nil {
      Menu {
        Text(localized("Intercambiar botones detectados"))
        ForEach(observed, id: \.self) { source in
          Menu(title(source)) {
            ForEach(observed.filter { $0 != source }, id: \.self) { other in
              Button(title(other)) {
                var updated = hub.settings
                updated.swapExtraButtons(source, other, observed: mask)
                save(updated)
              }
            }
          }
        }
        if hub.settings.extraButtons != nil {
          Divider()
          Button(localized("Restablecer")) {
            var updated = hub.settings
            updated.extraButtons = nil
            save(updated)
          }
        }
      } label: {
        Image(systemName: "arrow.left.arrow.right")
      }
      .menuStyle(.borderlessButton).fixedSize()
      .help(localized("Intercambiar botones detectados"))
      .accessibilityLabel(localized("Intercambiar botones detectados"))
      .disabled(!hub.active || hub.saving || hub.invalid || pad.id != hub.pad.id)
    }
  }

  private func title(_ source: Int) -> String {
    let target = hub.settings.extraButtons?[source - 10] ?? source
    if target == source { return "#\(source+1)" }
    return "#\(source+1) → #\(target+1)"
  }

  private func save(_ value: Settings) {
    guard hub.pad.id == pad.id else { return }
    hub.save(value, profiles: hub.profiles)
  }
}
