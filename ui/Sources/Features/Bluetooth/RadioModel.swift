import AppKit
import Combine

@MainActor final class RadioModel: ObservableObject {
  private let radio = PulsoRadio()
  @Published private(set) var state = PulsoRadioState.waiting
  @Published private(set) var devices: [PulsoCandidate] = []
  @Published var message = ""
  @Published var busy = false

  var active: Bool { state == .ready || state == .searching }

  var status: String {
    switch state {
    case .off: return localized("Activa Bluetooth en Ajustes del Sistema para buscar mandos.")
    case .denied: return localized("Permite el acceso a Bluetooth en Privacidad y seguridad.")
    case .unsupported: return localized("Bluetooth no está disponible en este Mac.")
    case .searching: return localized("Buscando mandos cercanos…")
    case .ready: return localized("Pon el mando en modo de emparejamiento y pulsa Buscar.")
    case .failed: return localized("No se pudo buscar mandos.")
    default: return localized("Comprobando Bluetooth…")
    }
  }

  func start() {
    radio.changed = { [weak self] in
      guard let self else { return }
      state = radio.state
      devices = radio.devices
    }
    radio.start()
  }

  func stop() {
    radio.changed = nil
    radio.stop()
  }

  func search() {
    message = ""
    radio.search()
  }

  func disconnect(_ device: PulsoCandidate) {
    busy = true
    radio.disconnect(device.identifier) { [weak self] success in
      Task { @MainActor in
        self?.busy = false
        self?.message = localized(
          success ? "Mando desconectado." : "Comprueba la conexión en Ajustes de Bluetooth.")
      }
    }
  }

  static func openSettings() {
    guard let url = URL(string: "x-apple.systempreferences:com.apple.BluetoothSettings") else {
      return
    }
    NSWorkspace.shared.open(url)
  }

  func settings() {
    let destination =
      state == .denied
      ? "com.apple.preference.security?Privacy_Bluetooth" : "com.apple.BluetoothSettings"
    guard let url = URL(string: "x-apple.systempreferences:" + destination),
      NSWorkspace.shared.open(url)
    else {
      message = localized("Abre Ajustes del Sistema → Bluetooth.")
      return
    }
  }
}
