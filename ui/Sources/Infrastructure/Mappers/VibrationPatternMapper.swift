private struct VibrationPatternDTO: Codable {
  let low: Int
  let high: Int
  let duration: Int
  let repeats: Int
}

extension VibrationPattern: Codable {
  init(from decoder: Decoder) throws {
    let dto = try VibrationPatternDTO(from: decoder)
    self.init(
      low: dto.low,
      high: dto.high,
      duration: dto.duration,
      repeats: dto.repeats)
  }

  func encode(to encoder: Encoder) throws {
    let dto = VibrationPatternDTO(
      low: self.low,
      high: self.high,
      duration: self.duration,
      repeats: self.repeats)
    try dto.encode(to: encoder)
  }
}
