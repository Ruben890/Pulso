import AppKit
import UniformTypeIdentifiers

@MainActor final class AppLauncher: ObservableObject {
  private let feeds = NSMapTable<NSNumber, GameProfileFeed>.strongToWeakObjects()

  func toggleMotion(_ device: Pad) {
    guard let app = NSWorkspace.shared.frontmostApplication,
      let feed = feeds.object(forKey: NSNumber(value: app.processIdentifier))
    else { return }
    let key = device.sharedKey
    if !feed.pausedMotion.insert(key).inserted { feed.pausedMotion.remove(key) }
  }

  @Published var message = ""
  @Published var busy = false
  @Published var favorites =
    AppPreferences.standard.favorites
  {
    didSet { AppPreferences.standard.favorites = favorites }
  }

  var prepare: (URL) async -> Bool = { _ in false }
  var motorProfiles: () throws -> [GameMotorPower] = { [] }
  var bluetoothProfiles: () throws -> [BluetoothGameSession] = { [] }
  var joyCons: (String) -> [String: String] = { _ in [:] }
  var allowed: () -> Bool = { false }

  func add(_ url: URL) {
    guard url.pathExtension == DriverCommand.appExtension, let app = Bundle(url: url),
      app.executableURL != nil, app.bundleIdentifier != Bundle.main.bundleIdentifier
    else {
      message = localized(LauncherMessage.selectADifferentApplication)
      return
    }
    message = ""
    if !favorites.contains(url.path) { favorites.append(url.path) }
  }

  func choose(save: Bool) {
    let panel = NSOpenPanel()
    panel.allowedContentTypes = [.applicationBundle]
    panel.directoryURL = URL(fileURLWithPath: BundlePath.applications)
    panel.prompt = save ? localized(CommonMessage.add) : localized(LauncherMessage.open)
    guard panel.runModal() == .OK, let url = panel.url else { return }
    if save {
      add(url)
    } else {
      launch(url)
    }
  }

  func launch(_ url: URL) {
    guard allowed(), !busy, let bundle = Bundle(url: url), let executable = bundle.executableURL,
      executable != Bundle.main.executableURL, url.pathExtension == DriverCommand.appExtension,
      let libs = Bundle.main.resourceURL?.appendingPathComponent(BundlePath.usbFolder),
      !libs.path.contains(BundlePath.searchPathSeparator),
      LauncherFiles.hasUSBAdapter(in: libs)
    else {
      message = localized(LauncherMessage.checkTheApplicationAndTheAdapterInstallation)
      return
    }
    if let app = NSWorkspace.shared.runningApplications.first(where: {
      $0.executableURL == executable
    }) {
      if (try? bluetoothProfiles().isEmpty) == false || (try? motorProfiles().isEmpty) == false {
        message = localized(LauncherMessage.relaunchGame)
      } else {
        inspect(app, libs: libs)
      }
      return
    }
    busy = true
    message = localized(LauncherMessage.openingText) + url.deletingPathExtension().lastPathComponent
    Task { [self] in
      defer { busy = false }
      var bluetooth = [String: String]()
      var calibrated = false
      do {
        let sessions = try bluetoothProfiles()
        let motors = try motorProfiles()
        if !sessions.isEmpty || !motors.isEmpty, let library = BluetoothRuntime.library(for: bundle)
        {
          bluetooth = try BluetoothGameSession.environment(
            sessions, library: library, motors: motors, game: url.path)
          calibrated = true
        } else {
          bluetooth[BluetoothGameMap.environmentKey] = try BluetoothGameMap.mapping(
            for: sessions.map(\.settings))
        }
      } catch BluetoothGameMap.Failure.conflictingProfiles {
        message = localized(
          LauncherMessage.theseBluetoothXboxControllersUseDifferentMappings
        )
        return
      } catch {
        message = localized(CommonMessage.cannotReadProfile)
        return
      }
      guard await prepare(executable) else {
        message =
          localized(
            LauncherMessage.couldNotShareTheControllerQuitApps
          )
        return
      }
      guard allowed() else {
        message = localized(LauncherMessage.perAppControlDisabled)
        return
      }
      let config = NSWorkspace.OpenConfiguration()
      var environment = [
        DriverEnvironment.fallbackLibraryPath: libs.path,
        DriverEnvironment.share: DriverProtocol.enabled,
      ]
      let motionOptions = joyCons(url.path)
      environment.merge(motionOptions) { _, new in new }
      if motionOptions[DriverEnvironment.imu] != nil, !calibrated,
        let library = BluetoothRuntime.library(for: bundle)
      {
        bluetooth[DriverEnvironment.dynamicAPI] = library.path
        calibrated = true
      }
      environment.merge(bluetooth) { _, new in new }
      let feed = calibrated ? GameProfileFeed(initial: bluetooth) : nil
      environment[DriverEnvironment.live] = feed?.token
      config.environment = environment
      do {
        let app = try await NSWorkspace.shared.openApplication(at: url, configuration: config)
        if let path = bluetooth[DriverEnvironment.dynamicAPI] {
          if let feed { feeds.setObject(feed, forKey: NSNumber(value: app.processIdentifier)) }
          feed?.follow(app) { [weak self, weak feed] in
            guard let self, self.allowed() else { return nil }
            return try BluetoothGameSession.environment(
              self.bluetoothProfiles(), library: URL(fileURLWithPath: path),
              motors: self.motorProfiles(), game: url.path, pausedMotion: feed?.pausedMotion ?? [])
          }
        }
        try await Task.sleep(for: .seconds(3))
        if calibrated {
          let loaded = await Self.loaded(
            bluetooth[DriverEnvironment.dynamicAPI] ?? "", pid: app.processIdentifier)
          message =
            loaded
            ? localized(LauncherMessage.sdl3AdapterLoadedPerControllerProfiles)
            : localized(LauncherMessage.theGameDidNotConfirmTheSdl3)
        } else if !bluetooth.isEmpty {
          message = localized(LauncherMessage.bluetoothMappingSentToTheGameCheck)
        } else {
          inspect(app, libs: libs)
        }
      } catch {
        feed?.close()
        message = error.localizedDescription
      }
    }
  }

  private func inspect(_ app: NSRunningApplication, libs: URL) {
    let pid = app.processIdentifier
    let expected = libs.appendingPathComponent(BundlePath.usbLibrary).resolvingSymlinksInPath().path
    let name = app.localizedName ?? localized(CommonMessage.application)
    Task { [self] in
      let loaded = await Self.loaded(expected, pid: pid)
      message =
        name
        + (loaded
          ? localized(LauncherMessage.usbAdapterLoaded)
          : localized(
            LauncherMessage.adapterNotConfirmedIfTheAppWas
          ))
    }
  }

  private static func loaded(_ expected: String, pid: pid_t) async -> Bool {
    let tool = URL(fileURLWithPath: SystemTool.openFiles)
    guard
      let output = try? await ToolRunner(timeout: 15).run(
        tool, arguments: SystemTool.openFileArguments(pid: pid))
    else { return false }
    let nameField = SystemTool.nameField + expected
    return String(decoding: output.data, as: UTF8.self).split(separator: "\n").contains {
      $0 == nameField
    }
  }
}
