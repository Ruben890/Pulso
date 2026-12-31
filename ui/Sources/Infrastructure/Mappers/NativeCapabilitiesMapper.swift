private struct NativeCapabilitiesDTO: Decodable {
  let buttons: Int?
  let axes: Int?
  let hat: Int?
  let transport: String?
  let batteryPercent: Int?
  let extendedLab: Int?
  let pulseAvailable: Int?
}

extension NativeCapabilities: Decodable {
  init(from decoder: Decoder) throws {
    let dto = try NativeCapabilitiesDTO(from: decoder)
    self.init(
      buttons: dto.buttons,
      axes: dto.axes,
      hat: dto.hat,
      transport: dto.transport,
      batteryPercent: dto.batteryPercent,
      extendedLab: dto.extendedLab,
      pulseAvailable: dto.pulseAvailable)
  }
}
