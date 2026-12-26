import Foundation

enum Transport: String, Decodable {
  case paired = "Paired"
  case gip = "GIP"
  case xbox = "Xbox360"
  case gamepad = "HID Gamepad"
  case joystick = "HID Joystick"
}

enum ConnectionMedium: String, Decodable {
  case usb
  case bluetooth
}

struct Pad: Identifiable, Decodable, Equatable {
  let id: String
  var connection: String? = nil
  var ambiguousLink: Bool? = nil
  var transportSerial: String? = nil
  var usbMotors: Int? = nil
  var hapticRegistry: String? = nil
  var hid: NativeCapabilities? = nil
  var offline: Int? = nil
  var isOffline: Bool { offline == 1 }
  var medium: ConnectionMedium? = nil
  var isBluetooth: Bool { medium == .bluetooth }
  let vid, pid, approved: Int
  let product: String
  var manufacturer: String? = nil

  var brand: String? {
    guard let text = manufacturer?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty
    else { return nil }
    return text
  }

  var published: Int? = nil
  var nativeHID: Int? = nil
  let serial: String?
  let leftYToRightXPermille: Int?
  let `protocol`: Transport
  var visualModel: Glyph? = nil
  var profile: DeviceProfile? { ProfileCatalog.bundled.first { $0.vid == vid && $0.pid == pid } }
  var title: String {
    if let alias = UserDefaults.standard.string(forKey: aliasKey) { return alias }
    return detectedTitle
  }

  var aliasKey: String { "controllerName." + sharedKey }

  var detectedTitle: String {
    if wiredSeries { return "Xbox Series X|S" }
    let text = product.trimmingCharacters(in: .whitespacesAndNewlines)
    if !text.isEmpty { return text }
    return profile?.appearance?.name ?? brand
      ?? localized(isBluetooth ? "Mando Bluetooth" : "Mando USB")
  }
  enum Reading: String { case lab, center, circle }

  func arguments(for reading: Reading) -> [String] {
    if isBluetooth, let connection { return ["bluetooth", reading.rawValue, connection] }
    if reading == .lab, nativeHID == 1, let hapticRegistry, hid?.extendedLab == 1 {
      return ["native", "lab", hapticRegistry]
    }
    if reading == .lab, nativeHID == 1 { return ["test", "--device", id] }
    return [reading.rawValue, "--device", id]
  }

  var editable: Bool {
    if isBluetooth {
      return !isOffline && nativeHID == 1 && connection != nil && vid == 0x045e && pid == 0x0b13
        && (serial?.utf8.count ?? 0) <= 100
    }
    return (approved == 1 || published == 1) && self.protocol == .gip
      && (!(serial ?? "").isEmpty || hasPortIdentity)
      && (serial?.utf8.count ?? 0) <= 100
  }
  var hasPortIdentity: Bool {
    !isBluetooth && (serial ?? "").isEmpty && (1...20).contains(id.utf8.count)
      && id.utf8.allSatisfy { (48...57).contains($0) }
  }

  var modelPrefix: String { "\(vid)-\(pid)-" }

  var key: String {
    let suffix = (serial ?? "").utf8.map { String(format: "%02x", $0) }.joined()
    let model = "\(vid)-\(pid)-"
    if isBluetooth { return model + "bt-" + (suffix.isEmpty ? id : suffix) }
    if hasPortIdentity { return model + "port-" + id }
    if suffix.isEmpty {
      return model + "local-" + id.utf8.prefix(100).map { String(format: "%02x", $0) }.joined()
    }
    return model + suffix
  }
  var registrationKey: String {
    guard !isBluetooth, (serial ?? "").isEmpty else { return key }
    return modelPrefix + id
  }

  static let empty = Pad(
    id: "", vid: 0, pid: 0, approved: 0, product: localized("Sin mandos"), serial: nil,
    leftYToRightXPermille: nil, protocol: .gamepad)
}
