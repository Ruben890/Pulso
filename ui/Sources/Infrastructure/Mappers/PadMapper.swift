extension Transport: Decodable {}

extension ConnectionMedium: Decodable {}

private struct PadDTO: Decodable {
  let id: String
  let connection: String?
  let ambiguousLink: Bool?
  let transportSerial: String?
  let usbMotors: Int?
  let hapticRegistry: String?
  let hid: NativeCapabilities?
  let offline: Int?
  let medium: ConnectionMedium?
  let vid: Int
  let pid: Int
  let approved: Int
  let product: String
  let manufacturer: String?
  let published: Int?
  let nativeHID: Int?
  let serial: String?
  let leftYToRightXPermille: Int?
  let `protocol`: Transport
  let visualModel: Glyph?
}

extension Pad: Decodable {
  init(from decoder: Decoder) throws {
    let dto = try PadDTO(from: decoder)
    self.init(
      id: dto.id,
      connection: dto.connection,
      ambiguousLink: dto.ambiguousLink,
      transportSerial: dto.transportSerial,
      usbMotors: dto.usbMotors,
      hapticRegistry: dto.hapticRegistry,
      hid: dto.hid,
      offline: dto.offline,
      medium: dto.medium,
      vid: dto.vid,
      pid: dto.pid,
      approved: dto.approved,
      product: dto.product,
      manufacturer: dto.manufacturer,
      published: dto.published,
      nativeHID: dto.nativeHID,
      serial: dto.serial,
      leftYToRightXPermille: dto.leftYToRightXPermille,
      protocol: dto.protocol,
      visualModel: dto.visualModel)
  }
}
