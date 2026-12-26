import Foundation

enum Transport: String, Decodable {
  case gip = "GIP"
  case xbox = "Xbox360"
  case gamepad = "HID Gamepad"
  case joystick = "HID Joystick"
}

struct Pad: Identifiable, Decodable, Equatable {
  let id: String
  var connection: String? = nil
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

  var aliasKey: String { "controllerName." + registrationKey }

  var detectedTitle: String {
    let text = product.trimmingCharacters(in: .whitespacesAndNewlines)
    if !text.isEmpty { return text }
    return profile?.appearance?.name ?? brand ?? localized("Mando USB")
  }
  var editable: Bool {
    (approved == 1 || published == 1) && self.protocol == .gip && !(serial ?? "").isEmpty
      && (serial?.utf8.count ?? 0) <= 100
  }
  var key: String {
    "\(vid)-\(pid)-" + (serial ?? "").utf8.map { String(format: "%02x", $0) }.joined()
  }
  var registrationKey: String {
    guard (serial ?? "").isEmpty else { return key }
    return key + id
  }

  static let empty = Pad(
    id: "", vid: 0, pid: 0, approved: 0, product: localized("Sin mandos"), serial: nil,
    leftYToRightXPermille: nil, protocol: .gamepad)
}
