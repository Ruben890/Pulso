import Foundation

struct NativeCapabilities: Decodable, Equatable {
  let buttons: Int?
  let axes: Int?
  let hat: Int?
  let transport: String?
  let batteryPercent: Int?
  var extendedLab: Int? = nil
  var pulseAvailable: Int? = nil
}

extension Pad {
  var batteryLevel: Int? {
    guard let level = hid?.batteryPercent, (0...100).contains(level) else { return nil }
    return level
  }

  var bluetoothSummary: String {
    var details = [brand, "Bluetooth"].compactMap { $0 }
    if let buttons = hid?.buttons { details.append(localized("%ld botones", buttons)) }
    if let axes = hid?.axes { details.append(localized("%ld ejes", axes)) }
    return details.joined(separator: " · ")
  }
}

extension Pad {
  var menuConnection: String {
    if isOffline { return localized("Sin conexión") }
    if isBluetooth { return localized("Bluetooth conectado") }
    return localized("USB conectado")
  }
}
