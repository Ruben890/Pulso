import SwiftUI

struct Library: View {
  @EnvironmentObject var hub: Hub
  @AppStorage("language") private var language = AppLanguage.system
  @State private var forgetting: Pad?
  @State private var deleting: Pad?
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
        Text(localized("MANDOS · %ld", hub.pads.count + hub.remembered.count + hub.available.count))
          .font(.caption.bold()).foregroundStyle(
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
                if !device.isBluetooth {
                  Button(localized("Quitar de Mis mandos")) { forgetting = device }
                } else {
                  Button(localized("Ajustes de Bluetooth")) { RadioModel.openSettings() }
                }
                Button(localized("Eliminar mando"), role: .destructive) {
                  deleting = device
                }
              }
          }
          ForEach(hub.available + hub.remembered) { device in
            Button {
              preferences = false
              if device.isOffline { RadioModel.openSettings() } else { hub.addingController = true }
            } label: {
              Label(
                hub.listTitle(device),
                systemImage: device.isOffline ? "circle.dashed" : "gamecontroller"
              )
              .lineLimit(2).frame(maxWidth: .infinity, alignment: .leading).padding(10)
              .foregroundStyle(device.isOffline ? Color.secondary : .primary)
            }.buttonStyle(.plain).help(
              device.isOffline ? localized("Sin conexión") : localized("Añadir mando"))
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
              HomeControllers()
              if hub.active {
                SelectedController { deleting = $0 }.id(hub.pad.id + language.rawValue)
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
    }.onReceive(
      NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)
    ) { _ in Task { await hub.refresh() } }
    .onChange(of: hub.profileRequest) { if hub.profileRequest != nil { preferences = false } }
    .onChange(of: hub.addingController) { if hub.addingController { preferences = false } }
    .alert(item: $forgetting) { device in
      Alert(
        title: Text(localized("¿Quitar el mando de Inicio?")),
        message: Text(
          device.title + "\n" + localized("Conservarás los perfiles y la calibración.")),
        primaryButton: .destructive(Text("OK")) {
          if hub.pads.contains(device) { hub.forget(device) }
        },
        secondaryButton: .cancel(Text(localized("Cancelar"))))
    }
    .alert(
      localized("¿Eliminar el mando y todos sus perfiles?"),
      isPresented: Binding(
        get: { deleting != nil }, set: { if !$0 { deleting = nil } }
      ), presenting: deleting
    ) { device in
      Button(localized("Cancelar"), role: .cancel) {}
      Button(localized("Eliminar mando"), role: .destructive) { hub.deleteController(device) }
    } message: { device in
      Text(
        device.title + "\n"
          + localized(
            "Se eliminarán todos sus perfiles, incluido el principal, la calibración, el nombre y las pruebas. También se eliminará la apariencia de este mando."
          ))
    }
    .task(id: hub.detected.map(\.id).sorted()) { await hub.monitorPower() }
    .frame(minWidth: 780, minHeight: 540)
  }
}
