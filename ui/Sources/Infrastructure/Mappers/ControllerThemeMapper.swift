extension SurfacePattern: Codable {}

private struct ControllerThemeDTO: Codable {
  let version: Int
  let name: String
  let pattern: SurfacePattern
  let shell: String
  let grip: String
  let accent: String
  let opacity: Int
}

extension ControllerTheme: Codable {
  init(from decoder: Decoder) throws {
    let dto = try ControllerThemeDTO(from: decoder)
    self.init(
      version: dto.version,
      name: dto.name,
      pattern: dto.pattern,
      shell: dto.shell,
      grip: dto.grip,
      accent: dto.accent,
      opacity: dto.opacity)
  }

  func encode(to encoder: Encoder) throws {
    let dto = ControllerThemeDTO(
      version: self.version,
      name: self.name,
      pattern: self.pattern,
      shell: self.shell,
      grip: self.grip,
      accent: self.accent,
      opacity: self.opacity)
    try dto.encode(to: encoder)
  }
}

extension FactoryTheme: Decodable {}
