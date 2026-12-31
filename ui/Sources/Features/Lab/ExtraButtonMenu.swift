import SwiftUI

struct ExtraButtonMenu: View {
  @EnvironmentObject private var hub: Hub
  let pad: Pad
  let mask: Int

  var body: some View {
    let observed = Settings.observedExtraButtons(mask)
    if observed.count > 1 || hub.settings.extraButtons != nil {
      Menu {
        Text(localized(LabMessage.swapDetectedButtons))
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
          Button(localized(LabMessage.reset)) {
            var updated = hub.settings
            updated.extraButtons = nil
            save(updated)
          }
        }
      } label: {
        Image(systemName: SystemSymbol.arrowLeftArrowRight.rawValue)
      }
      .menuStyle(.borderlessButton).fixedSize()
      .help(localized(LabMessage.swapDetectedButtons))
      .accessibilityLabel(localized(LabMessage.swapDetectedButtons))
      .disabled(!hub.active || hub.saving || hub.invalid || pad.id != hub.pad.id)
    }
  }

  private func title(_ source: Int) -> String {
    let target = hub.settings.extraButtons?[source - 10] ?? source
    if target == source { return DisplayFormat.button(source) }
    return DisplayFormat.mapping(source, target)
  }

  private func save(_ value: Settings) {
    guard hub.pad.id == pad.id else { return }
    hub.save(value, profiles: hub.profiles)
  }
}
