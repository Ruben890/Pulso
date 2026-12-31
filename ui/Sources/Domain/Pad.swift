import Foundation

struct Pad: Identifiable, Equatable {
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

  var editable: Bool {
    if isBluetooth {
      return !isOffline && nativeHID == 1 && connection != nil && vid == 0x045e && pid == 0x0b13
        && (serial?.utf8.count ?? 0) <= ProfilePath.serialByteLimit
    }
    return (approved == 1 || published == 1) && self.protocol == .gip
      && (!(serial ?? "").isEmpty || hasPortIdentity)
      && (serial?.utf8.count ?? 0) <= ProfilePath.serialByteLimit
  }
  var hasPortIdentity: Bool {
    !isBluetooth && (serial ?? "").isEmpty && ProfilePath.portLength.contains(id.utf8.count)
      && id.utf8.allSatisfy { (48...57).contains($0) }
  }

  var modelPrefix: String { ProfilePath.modelPrefix(vid, pid) }

  var key: String {
    let suffix = (serial ?? "").utf8.map { String(format: ProfilePath.hexFormat, $0) }.joined()
    let model = modelPrefix
    if isBluetooth { return model + ProfilePath.wirelessPrefix + (suffix.isEmpty ? id : suffix) }
    if hasPortIdentity { return model + ProfilePath.portPrefix + id }
    if suffix.isEmpty {
      return model + ProfilePath.localPrefix
        + id.utf8.prefix(ProfilePath.serialByteLimit).map {
          String(format: ProfilePath.hexFormat, $0)
        }.joined()
    }
    return model + suffix
  }
  var registrationKey: String {
    guard !isBluetooth, (serial ?? "").isEmpty else { return key }
    return modelPrefix + id
  }
}
