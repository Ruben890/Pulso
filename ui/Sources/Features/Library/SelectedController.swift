import SwiftUI

struct SelectedController: View {
  @EnvironmentObject var hub: Hub

  @State private var showProfiles = false

  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      HStack(spacing: 18) {
        Art(hub.pad).frame(width: 178, height: 128)
        VStack(alignment: .leading, spacing: 7) {
          Text(hub.pad.title).font(.title.bold()).lineLimit(2)
          HStack {
            Circle().fill(.green).frame(width: 8, height: 8)
            Text(hub.status)
          }
          HStack(spacing: 4) {
            Text(hub.profileStatus)
            HelpIcon(.profile)
          }
          if hub.canEdit {
            HStack(spacing: 4) {
              Text(
                hub.calibrated
                  ? localized("Calibración guardada") : localized("Calibración pendiente"))
              HelpIcon(.calibration)
            }
          }
        }.foregroundStyle(.primary)
      }
      HStack {
        Route(
          screen: .editor, title: hub.canEdit ? localized("Configurar") : localized("Ver botones"),
          glyph: "slider.horizontal.3"
        ).buttonStyle(.borderedProminent)
        Button {
          hub.showLab()
        } label: {
          Label(localized("Probar"), systemImage: "waveform.path.ecg").frame(maxWidth: .infinity)
        }
        Route(screen: .appearance, title: localized("Personalizar"), glyph: "paintpalette")
      }.controlSize(.large)
      HStack {
        TestSummary(pad: hub.pad)
        Spacer()
        Button {
          showProfiles = true
        } label: {
          Label(
            hub.pad.hasDraft ? localized("Configurar borrador") : localized("Perfiles"),
            systemImage: "square.stack"
          )
        }
        .onChange(of: hub.profileRequest, initial: true) {
          if hub.profileRequest == hub.pad.id {
            showProfiles = true
            hub.profileRequest = nil
          }
        }
        .sheet(isPresented: $showProfiles) { ProfileManager().environmentObject(hub) }
      }
    }.padding(16).background(.quaternary.opacity(0.45), in: RoundedRectangle(cornerRadius: 16))
  }
}

private struct TestSummary: View {
  @AppStorage var status: String
  @State private var expanded = false

  init(pad: Pad) { _status = AppStorage(wrappedValue: localized("Sin probar"), pad.labKey) }

  var body: some View {
    DisclosureGroup(isExpanded: $expanded) {
      Text(status).frame(maxWidth: .infinity, alignment: .leading).fixedSize(
        horizontal: false, vertical: true)
    } label: {
      Text(localized("Última prueba · ") + String(status.prefix { $0 != "·" }))
    }.font(.callout).foregroundStyle(.secondary)
  }
}
