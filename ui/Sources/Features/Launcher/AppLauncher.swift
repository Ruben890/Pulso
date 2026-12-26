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
  @Published var favorites = UserDefaults.standard.stringArray(forKey: "launcher.favorites") ?? [] {
    didSet { UserDefaults.standard.set(favorites, forKey: "launcher.favorites") }
  }

  var prepare: (URL) async -> Bool = { _ in false }
  var motorProfiles: () throws -> [GameMotorPower] = { [] }
  var bluetoothProfiles: () throws -> [BluetoothGameSession] = { [] }
  var joyCons: (String) -> [String: String] = { _ in [:] }
  var allowed: () -> Bool = { false }

  func add(_ url: URL) {
    guard url.pathExtension == "app", let app = Bundle(url: url),
      app.executableURL != nil, app.bundleIdentifier != Bundle.main.bundleIdentifier
    else {
      message = localized("Selecciona otra aplicación.")
      return
    }
    message = ""
    if !favorites.contains(url.path) { favorites.append(url.path) }
  }

  func choose(save: Bool) {
    let panel = NSOpenPanel()
    panel.allowedContentTypes = [.applicationBundle]
    panel.directoryURL = URL(fileURLWithPath: "/Applications")
    panel.prompt = save ? localized("Añadir") : localized("Abrir")
    guard panel.runModal() == .OK, let url = panel.url else { return }
    if save {
      add(url)
    } else {
      launch(url)
    }
  }

  func launch(_ url: URL) {
    guard allowed(), !busy, let bundle = Bundle(url: url), let executable = bundle.executableURL,
      executable != Bundle.main.executableURL, url.pathExtension == "app",
      let libs = Bundle.main.resourceURL?.appendingPathComponent("usb-adapter/lib"),
      !libs.path.contains(":"),
      FileManager.default.fileExists(atPath: libs.appendingPathComponent("libusb-1.0.dylib").path)
    else {
      message = localized("Comprueba la aplicación y la instalación del adaptador.")
      return
    }
    if let app = NSWorkspace.shared.runningApplications.first(where: {
      $0.executableURL == executable
    }) {
      if (try? bluetoothProfiles().isEmpty) == false || (try? motorProfiles().isEmpty) == false {
        message = localized(
          "Cierra el juego y ábrelo desde Pulso para actualizar los perfiles.")
      } else {
        inspect(app, libs: libs)
      }
      return
    }
    busy = true
    message = localized("Abriendo ") + url.deletingPathExtension().lastPathComponent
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
          "Los Xbox Bluetooth usan mapas distintos. SDL comparte los botones por modelo. Elige el mismo mapa en ambos o desconecta uno."
        )
        return
      } catch {
        message = localized("Error al leer el perfil")
        return
      }
      guard await prepare(executable) else {
        message =
          localized(
            "No se pudo compartir el mando. Cierra las apps que lo estén usando directamente y vuelve a intentarlo."
          )
        return
      }
      guard allowed() else {
        message = localized("Control por aplicación desactivado")
        return
      }
      let config = NSWorkspace.OpenConfiguration()
      var environment = ["DYLD_FALLBACK_LIBRARY_PATH": libs.path, "PULSO_SHARE": "1"]
      let motionOptions = joyCons(url.path)
      environment.merge(motionOptions) { _, new in new }
      if motionOptions[NintendoMotion.environment] != nil, !calibrated,
        let library = BluetoothRuntime.library(for: bundle)
      {
        bluetooth["SDL3_DYNAMIC_API"] = library.path
        calibrated = true
      }
      environment.merge(bluetooth) { _, new in new }
      let feed = calibrated ? GameProfileFeed(initial: bluetooth) : nil
      environment["PULSO_LIVE_V1"] = feed?.token
      config.environment = environment
      do {
        let app = try await NSWorkspace.shared.openApplication(at: url, configuration: config)
        if let path = bluetooth["SDL3_DYNAMIC_API"] {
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
            bluetooth["SDL3_DYNAMIC_API"] ?? "", pid: app.processIdentifier)
          message =
            loaded
            ? localized("Adaptador SDL3 cargado · Perfiles por mando")
            : localized(
              "El juego no confirmó el adaptador SDL3. Comprueba la entrada en sus ajustes.")
        } else if !bluetooth.isEmpty {
          message = localized(
            "Mapa Bluetooth enviado al juego. Comprueba los botones en los ajustes de SDL.")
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
    let expected = libs.appendingPathComponent("libusb-1.0.dylib").resolvingSymlinksInPath().path
    let name = app.localizedName ?? localized("Aplicación")
    Task { [self] in
      let loaded = await Self.loaded(expected, pid: pid)
      message =
        name
        + (loaded
          ? localized(" · Adaptador USB cargado")
          : localized(
            " · No se confirmó la carga. Si ya estaba abierta, guarda y ciérrala antes de reintentar."
          ))
    }
  }

  private static func loaded(_ expected: String, pid: pid_t) async -> Bool {
    await Task.detached {
      let process = Process()
      let pipe = Pipe()
      process.executableURL = URL(fileURLWithPath: "/usr/sbin/lsof")
      process.arguments = ["-p", String(pid), "-Fn"]
      process.standardOutput = pipe
      do { try process.run() } catch { return false }
      let data = pipe.fileHandleForReading.readDataToEndOfFile()
      process.waitUntilExit()
      return String(decoding: data, as: UTF8.self).split(separator: "\n").contains {
        $0 == "n" + expected
      }
    }.value
  }
}
