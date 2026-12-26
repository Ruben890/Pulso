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
  var published: Int? = nil
  var nativeHID: Int? = nil
  let serial: String?
  let leftYToRightXPermille: Int?
  let `protocol`: Transport
  var visualModel: Glyph? = nil
  var profile: DeviceProfile? { ProfileCatalog.bundled.first { $0.vid == vid && $0.pid == pid } }
  var title: String {
    profile?.appearance?.name ?? (product.isEmpty ? localized("Mando USB") : product)
  }
  var editable: Bool {
    (approved == 1 || published == 1) && self.protocol == .gip && !(serial ?? "").isEmpty
      && (serial?.utf8.count ?? 0) <= 100
  }
  var key: String {
    "\(vid)-\(pid)-" + (serial ?? "").utf8.map { String(format: "%02x", $0) }.joined()
  }
  static let preset: Pad = {
    let item = ProfileCatalog.bundled.first
    return Pad(
      id: "preset", vid: item?.vid ?? 0, pid: item?.pid ?? 0, approved: 0,
      product: item?.model ?? localized("Sin mandos"), serial: nil, leftYToRightXPermille: nil,
      protocol: item?.protocol ?? .gamepad)
  }()
}
