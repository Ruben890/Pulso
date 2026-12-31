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
          app.bundleIdentifier != Bundle.main.bundleIdentifier,
          url.pathExtension == DriverCommand.appExtension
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
        Text(localized(LauncherMessage.applications)).font(.title2.bold())
        Spacer()
        Menu(localized(LauncherMessage.addApplication)) {
          Button(localized(LauncherMessage.browseThisMac)) { apps.choose(save: true) }
          Section(localized(LauncherMessage.runningApplications)) {
            if running.isEmpty { Text(localized(LauncherMessage.noApplicationsAvailable)) }
            ForEach(running, id: \.self) { url in
              Button(url.deletingPathExtension().lastPathComponent) { apps.add(url) }
                .disabled(apps.favorites.contains(url.path))
            }
          }
        }.fixedSize()
      }
      HStack(spacing: 5) {
        Image(
          systemName: hub.temporaryActive
            ? SystemSymbol.checkmarkCircleFill.rawValue : SystemSymbol.pauseCircle.rawValue
        )
        .foregroundStyle(hub.temporaryActive ? Color.green : .secondary)
        Text(
          hub.temporaryActive
            ? localized(LauncherMessage.perAppControlEnabled)
            : localized(LauncherMessage.perAppControlDisabled)
        ).fontWeight(.medium)
        HelpIcon(.launcher)
      }
      Text(
        hub.temporaryActive
          ? localized(LauncherMessage.openCompatibleAppsFromPulsoToUse)
          : localized(LauncherMessage.turnItOnInSettingsToOpen)
      ).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
      if JoyConGrouping.available(hub.detected) {
        Toggle(localized(LauncherMessage.pairJoyConWhenOpeningCompatibleSdl), isOn: $combine)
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
          Button(
            active ? localized(LauncherMessage.check) : localized(LauncherMessage.openWithPulso)
          ) {
            apps.launch(url)
          }
          .disabled(!hub.temporaryActive)
          Button {
            apps.favorites.removeAll { $0 == path }
          } label: {
            Image(systemName: SystemSymbol.minusCircle.rawValue)
          }.help(localized(LauncherMessage.removeFromHome))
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
