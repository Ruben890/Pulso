import SwiftUI

struct TransportLinkMenu: View {
  @EnvironmentObject private var hub: Hub
  let pad: Pad

  var body: some View {
    let choices = hub.membership.wirelessKeys(for: pad)
    VStack(alignment: .leading, spacing: 4) {
      Menu(localized("Perfil Bluetooth por USB")) {
        ForEach(choices, id: \.self) { key in
          let name =
            UserDefaults.standard.string(forKey: "controllerName." + key)
            ?? key.components(separatedBy: "-bt-").first ?? pad.detectedTitle
          Button {
            UserDefaults.standard.set(key, forKey: pad.transportLinkKey)
            hub.select(pad.id)
            Task { await hub.refresh() }
          } label: {
            let title = name + " · " + String(key.suffix(6))
            if key == pad.linkedKey() {
              Label(title, systemImage: "checkmark")
            } else {
              Text(title)
            }
          }.disabled(hub.detected.contains { $0.id != pad.id && $0.sharedKey == key })
        }
        Button(localized("Usar perfil USB independiente")) {
          UserDefaults.standard.set("", forKey: pad.transportLinkKey)
          hub.select(pad.id)
          Task { await hub.refresh() }
        }
        Button(localized("Enlazar en Bluetooth…")) { RadioModel.openSettings() }
      }
      Text(
        localized(
          "Elige el mismo mando. Sin número de serie, la asociación se guarda para este puerto USB."
        )
      )
      .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
    }
  }
}
