import AppKit
import UniformTypeIdentifiers

@MainActor final class AppLauncher: ObservableObject {
  @Published var message = ""
  @Published var busy = false
  @Published var favorites = UserDefaults.standard.stringArray(forKey: "launcher.favorites") ?? [] {
    didSet { UserDefaults.standard.set(favorites, forKey: "launcher.favorites") }
  }

  var prepare: (URL) async -> Bool = { _ in false }
  var bluetoothProfiles: () throws -> [Settings] = { [] }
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
      if let profiles = try? bluetoothProfiles(), !profiles.isEmpty {
        message = localized(
          "Cierra el juego y ábrelo desde Pulso para actualizar los botones Bluetooth.")
      } else {
        inspect(app, libs: libs)
      }
      return
    }
    busy = true
    message = localized("Abriendo ") + url.deletingPathExtension().lastPathComponent
    Task {
      defer { busy = false }
      let mapping: String?
      do {
        mapping = try BluetoothGameMap.mapping(for: bluetoothProfiles())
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
      environment[BluetoothGameMap.environmentKey] = mapping
      config.environment = environment
      do {
        let app = try await NSWorkspace.shared.openApplication(at: url, configuration: config)
        try await Task.sleep(for: .seconds(3))
        if mapping != nil {
          message = localized(
            "Mapa Bluetooth enviado al juego. Comprueba los botones en los ajustes de SDL.")
        } else {
          inspect(app, libs: libs)
        }
      } catch { message = error.localizedDescription }
    }
  }

  private func inspect(_ app: NSRunningApplication, libs: URL) {
    let pid = app.processIdentifier
    let expected = libs.appendingPathComponent("libusb-1.0.dylib").resolvingSymlinksInPath().path
    let name = app.localizedName ?? localized("Aplicación")
    Task {
      let loaded = await Task.detached {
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
      message =
        name
        + (loaded
          ? localized(" · Adaptador USB cargado")
          : localized(
            " · No se confirmó la carga. Si ya estaba abierta, guarda y ciérrala antes de reintentar."
          ))
    }
  }
}
