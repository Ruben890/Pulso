private struct DeviceProfileDTO: Decodable {
  let vid: Int
  let pid: Int
  let enabled: Bool
  let model: String?
  let `protocol`: Transport
  let stickRadii: [Int]?
  let appearance: Appearance?
}

extension DeviceProfile: Decodable {
  init(from decoder: Decoder) throws {
    let dto = try DeviceProfileDTO(from: decoder)
    self.init(
      vid: dto.vid,
      pid: dto.pid,
      enabled: dto.enabled,
      model: dto.model,
      protocol: dto.protocol,
      stickRadii: dto.stickRadii,
      appearance: dto.appearance)
  }
}

private struct AppearanceDTO: Decodable {
  let name: String?
  let model: String?
  let theme: FactoryTheme?
}

extension Appearance: Decodable {
  init(from decoder: Decoder) throws {
    let dto = try AppearanceDTO(from: decoder)
    self.init(
      name: dto.name,
      model: dto.model,
      theme: dto.theme)
  }
}
