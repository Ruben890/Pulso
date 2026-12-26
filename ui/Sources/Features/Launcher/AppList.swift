import SwiftUI

struct AppList: View {
  @EnvironmentObject var hub: Hub
  @ObservedObject var apps: AppLauncher
  @AppStorage(JoyConGrouping.preference) private var combine = true
  @State private var running = [URL]()

  private func refresh() {
    running = Set(
      NSWorkspace.shared.runningApplications.compactMap { app -> URL? in
        guard app.activationPolicy == .regular, let url = app.bundleURL,
          app.bundleIdentifier != Bundle.main.bundleIdentifier, url.pathExtension == "app"
        else { return nil }
        return url
      }
    ).sorted {
      $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending
    }
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      HStack {
        Text(localized("Aplicaciones")).font(.title2.bold())
        Spacer()
        Menu(localized("Añadir aplicación")) {
          Button(localized("Buscar en el Mac…")) { apps.choose(save: true) }
          Section(localized("Aplicaciones abiertas")) {
            if running.isEmpty { Text(localized("Sin aplicaciones disponibles")) }
            ForEach(running, id: \.self) { url in
              Button(url.deletingPathExtension().lastPathComponent) { apps.add(url) }
                .disabled(apps.favorites.contains(url.path))
            }
          }
        }.fixedSize()
      }
      HStack(spacing: 5) {
        Image(systemName: hub.temporaryActive ? "checkmark.circle.fill" : "pause.circle")
          .foregroundStyle(hub.temporaryActive ? Color.green : .secondary)
        Text(
          hub.temporaryActive
            ? localized("Control por aplicación activo")
            : localized("Control por aplicación desactivado")
        ).fontWeight(.medium)
        HelpIcon(.launcher)
      }
      Text(
        hub.temporaryActive
          ? localized("Abre las apps compatibles desde Pulso para usar los perfiles de tus mandos.")
          : localized("Actívalo en Ajustes para abrir apps con tus perfiles.")
      ).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
      if JoyConGrouping.available(hub.detected) {
        Toggle(localized("Combinar Joy-Con al abrir juegos SDL compatibles"), isOn: $combine)
          .disabled(!hub.temporaryActive)
      }
      ForEach(apps.favorites, id: \.self) { path in
        let url = URL(fileURLWithPath: path)
        let active = running.contains { $0.path == path }
        HStack {
          Image(nsImage: NSWorkspace.shared.icon(forFile: path)).resizable().frame(
            width: 28, height: 28)
          Text(url.deletingPathExtension().lastPathComponent).help(path)
          Spacer()
          Button(active ? localized("Comprobar") : localized("Abrir con Pulso")) {
            apps.launch(url)
          }
          .disabled(!hub.temporaryActive)
          Button {
            apps.favorites.removeAll { $0 == path }
          } label: {
            Image(systemName: "minus.circle")
          }.help(localized("Quitar de Inicio"))
        }
      }
      if !apps.message.isEmpty { Text(apps.message).textSelection(.enabled) }
    }.disabled(apps.busy || hub.saving)
      .onAppear { refresh() }
      .onReceive(
        NSWorkspace.shared.notificationCenter.publisher(
          for: NSWorkspace.didLaunchApplicationNotification)
      ) { _ in refresh() }
      .onReceive(
        NSWorkspace.shared.notificationCenter.publisher(
          for: NSWorkspace.didTerminateApplicationNotification)
      ) { _ in refresh() }
  }
}
