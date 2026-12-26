import SwiftUI

enum SectionTab: String, CaseIterable {
  case summary = "Resumen"
  case mapping = "Mapeo"
  case sticks = "Calibración"
}

struct Editor: View {
  @EnvironmentObject var hub: Hub
  @State private var tab = SectionTab.mapping
  @State private var draft = Settings()
  @State private var highlight = 0
  @State private var saved = false

  var body: some View {
    VStack(spacing: 0) {
      Picker("", selection: $tab) {
        ForEach(SectionTab.allCases, id: \.self) { Text(localized($0.rawValue)) }
      }
      .pickerStyle(.segmented).frame(width: 350).padding().disabled(hub.saving)
      Divider()
      HStack(spacing: 0) {
        VStack(alignment: .leading, spacing: 12) {
          Text(hub.pad.title).font(.title.bold())
          Status()
          Spacer()
          Preview(pad: hub.pad, focus: tab == .mapping ? highlight : -1).id(hub.pad.id)
          Spacer()
          Label(
            hub.calibrated ? localized("Calibración guardada") : localized("Sin calibrar"),
            systemImage: "scope")
          Notice()
        }.padding(28).frame(maxWidth: .infinity)
        Divider()
        VStack(alignment: .leading, spacing: 14) {
          if !hub.active || !hub.pad.editable {
            ButtonMap(pad: hub.pad, draft: $draft, highlight: $highlight, saved: $saved).id(
              hub.pad.id)
          } else {
            switch tab {
            case .mapping:
              ButtonMap(pad: hub.pad, draft: $draft, highlight: $highlight, saved: $saved).id(
                hub.pad.id)
            case .sticks:
              Calibration(draft: $draft, saved: $saved).id(hub.pad.id)
            case .summary:
              Text(localized("Perfil del mando")).font(.title2.bold())
              Text(hub.pad.product)
              Text((hub.pad.isBluetooth ? "Bluetooth · " : "USB · ") + hub.pad.protocol.rawValue)
              Text(
                localized(
                  hub.pad.isBluetooth
                    ? "Abre el juego desde Pulso para aplicar la calibración y los botones de cada Xbox en SDL3 compatible. Si reconectas el mando o cambias de perfil, vuelve a abrir el juego."
                    : "El servicio HID lee el perfil de cada mando y aplica sus ajustes al recibir datos."
                )
              )
              Spacer()
            }
            if saved {
              Text(localized("Guardado en el perfil de este mando.")).foregroundStyle(
                .mint)
            }
            if tab != .summary {
              Button {
                hub.save(draft)
                saved = hub.settings == draft
              } label: {
                Label(localized("Guardar cambios"), systemImage: "square.and.arrow.down").frame(
                  maxWidth: .infinity)
              }
              .buttonStyle(.borderedProminent).tint(.mint).controlSize(.large).disabled(
                !hub.canEdit || draft == hub.settings)
            }
          }
        }.padding(24).frame(width: 338)
      }
    }.frame(minWidth: 800, minHeight: 560).preferredColorScheme(.dark).onAppear {
      draft = hub.settings
    }.onChange(of: hub.profiles.activeName) {
      draft = hub.settings
      saved = false
    }.onChange(of: hub.settings.triggerCurve) {
      draft.triggerCurve = hub.settings.triggerCurve
    }.onChange(of: hub.pad) {
      draft = hub.settings
      saved = false
    }
  }
}
