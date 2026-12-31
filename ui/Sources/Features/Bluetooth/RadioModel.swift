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
    case .off: return localized(BluetoothMessage.enableBluetoothHint)
    case .denied: return localized(BluetoothMessage.allowBluetoothAccessUnderPrivacySecurity)
    case .unsupported: return localized(BluetoothMessage.bluetoothIsUnavailableOnThisMac)
    case .searching: return localized(BluetoothMessage.lookingForNearbyControllers)
    case .ready: return localized(BluetoothMessage.putTheControllerInPairingModeThen)
    case .failed: return localized(BluetoothMessage.couldNotSearchForControllers)
    default: return localized(BluetoothMessage.checkingBluetooth)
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
          success
            ? BluetoothMessage.controllerDisconnected.rawValue
            : BluetoothMessage.checkTheConnectionInBluetoothSettings.rawValue)
      }
    }
  }

  static func openSettings() {
    guard let url = URL(string: BluetoothIdentifier.scheme + BluetoothIdentifier.settings) else {
      return
    }
    NSWorkspace.shared.open(url)
  }

  func settings() {
    let destination =
      state == .denied
      ? BluetoothIdentifier.privacy : BluetoothIdentifier.settings
    guard let url = URL(string: BluetoothIdentifier.scheme + destination),
      NSWorkspace.shared.open(url)
    else {
      message = localized(BluetoothMessage.openSystemSettingsBluetooth)
      return
    }
  }
}
