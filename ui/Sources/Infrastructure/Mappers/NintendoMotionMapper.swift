private struct NintendoMotionDTO: Codable {
  let sensitivity: [Int]
  let inverted: [Bool]
  let smoothing: Int
  let buttons: UInt32
  let left: Bool
}

extension NintendoMotion: Codable {
  init(from decoder: Decoder) throws {
    let dto = try NintendoMotionDTO(from: decoder)
    self.init(
      sensitivity: dto.sensitivity,
      inverted: dto.inverted,
      smoothing: dto.smoothing,
      buttons: dto.buttons,
      left: dto.left)
  }

  func encode(to encoder: Encoder) throws {
    let dto = NintendoMotionDTO(
      sensitivity: self.sensitivity,
      inverted: self.inverted,
      smoothing: self.smoothing,
      buttons: self.buttons,
      left: self.left)
    try dto.encode(to: encoder)
  }
}
