extension Angle: Codable {}

private struct ControlPlacementDTO: Codable {
  let id: Int
  let label: String
  let angle: Angle
  let x: Double
  let y: Double
}

extension ControlPlacement: Codable {
  init(from decoder: Decoder) throws {
    let dto = try ControlPlacementDTO(from: decoder)
    self.init(
      id: dto.id,
      label: dto.label,
      angle: dto.angle,
      x: dto.x,
      y: dto.y)
  }

  func encode(to encoder: Encoder) throws {
    let dto = ControlPlacementDTO(
      id: self.id,
      label: self.label,
      angle: self.angle,
      x: self.x,
      y: self.y)
    try dto.encode(to: encoder)
  }
}
