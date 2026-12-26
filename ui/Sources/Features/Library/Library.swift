import SwiftUI

struct Library: View {
  @EnvironmentObject var hub: Hub
  @AppStorage("language") private var language = AppLanguage.system
  @State private var forgetting: Pad?
  @State private var preferences = false
  var body: some View {
    HStack(spacing: 0) {
      VStack(alignment: .leading, spacing: 15) {
        Text("Pulso").font(.title.bold())
        Button {
          preferences = false
        } label: {
          Label(localized("Inicio"), systemImage: "house").font(.headline)
        }
        Text(localized("MANDOS · %ld", hub.pads.count)).font(.caption.bold()).foregroundStyle(
          .secondary)
        ScrollView {
          ForEach(Array(hub.pads.enumerated()), id: \.element.id) { index, device in
            Button {
              preferences = false
              hub.select(device.id)
            } label: {
              Label(device.title, systemImage: "\(index + 1).circle").lineLimit(2).frame(
                maxWidth: .infinity, alignment: .leading
              ).padding(10)
                .foregroundStyle(!preferences && device.id == hub.pad.id ? Color.white : .primary)
                .background(
                  !preferences && device.id == hub.pad.id ? Color.blue : .clear,
                  in: RoundedRectangle(cornerRadius: 9))
            }.buttonStyle(.plain).disabled(hub.saving)
              .contextMenu {
                Button(localized("Quitar de Mis mandos"), role: .destructive) {
                  forgetting = device
                }
              }
          }
          SavedControllers()
        }
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "—"
        let build = info?["CFBundleVersion"] as? String ?? "—"
        Text("Pulso \(version) (\(build))").font(.callout).foregroundStyle(.secondary)
        Divider()
        Button {
          preferences = true
        } label: {
          Label(localized("Ajustes"), systemImage: "gearshape")
        }
      }.buttonStyle(.plain).padding(20).frame(width: 205).background(.regularMaterial)
      Divider()
      VStack {
        if preferences {
          Preferences().id(language)
        } else {
          ScrollView {
            VStack(alignment: .leading, spacing: 20) {
              HStack {
                Text(localized("Inicio")).font(.largeTitle.bold())
                Spacer()
                Text(
                  hub.virtualActive
                    ? localized("Control virtual activo") : localized("Control virtual inactivo")
                )
                .foregroundStyle(.secondary)
                HelpIcon(.hid)
              }
              if hub.active {
                SelectedController().id(hub.pad.id + language.rawValue)
              } else {
                AddControllerButton { hub.addingController = true }
              }
              if !hub.virtualActive {
                Divider()
                AppList(apps: hub.apps)
              }
            }.padding(24).frame(maxWidth: 840)
          }
        }
        if !hub.connectionNotice.isEmpty {
          Label(hub.connectionNotice, systemImage: "checkmark.circle.fill").padding(6)
            .foregroundStyle(.green)
        }
        Notice()
      }.frame(maxWidth: .infinity, maxHeight: .infinity)
    }.onChange(of: hub.profileRequest) { if hub.profileRequest != nil { preferences = false } }
      .onChange(of: hub.addingController) { if hub.addingController { preferences = false } }
      .alert(item: $forgetting) { device in
        Alert(
          title: Text(localized("¿Quitar el mando de Inicio?")),
          message: Text(localized("Conservarás los perfiles y la calibración.")),
          primaryButton: .destructive(Text(localized("Quitar"))) { hub.forget(device) },
          secondaryButton: .cancel(Text(localized("Cancelar"))))
      }
      .frame(minWidth: 780, minHeight: 540)
  }
}
