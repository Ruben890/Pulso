private struct ControllerDesignDTO: Codable {
  let version: Int
  let name: String
  let model: Glyph
}

extension ControllerDesign: Codable {
  init(from decoder: Decoder) throws {
    let dto = try ControllerDesignDTO(from: decoder)
    self.init(
      version: dto.version,
      name: dto.name,
      model: dto.model)
  }

  func encode(to encoder: Encoder) throws {
    let dto = ControllerDesignDTO(
      version: self.version,
      name: self.name,
      model: self.model)
    try dto.encode(to: encoder)
  }
}

private struct SavedControllerDTO: Codable {
  let id: Int
  let design: ControllerDesign
}

extension SavedController: Codable {
  init(from decoder: Decoder) throws {
    let dto = try SavedControllerDTO(from: decoder)
    self.init(
      id: dto.id,
      design: dto.design)
  }

  func encode(to encoder: Encoder) throws {
    let dto = SavedControllerDTO(
      id: self.id,
      design: self.design)
    try dto.encode(to: encoder)
  }
}
