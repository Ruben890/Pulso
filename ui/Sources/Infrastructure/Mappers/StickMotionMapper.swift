private struct StickMotionDTO: Codable {
  let stick: StickMotion.Side
  let sensitivity: Double
  let verticalSensitivity: Double?
  let deadzone: Double
  let invertX: Bool
  let invertY: Bool
  let activation: Int
  let gameOutput: Bool?
  let quadratic: Bool?
  let toggle: Bool?
  let smoothOutput: Bool?
  let consumeStick: Bool?
}

extension StickMotion: Codable {
  init(from decoder: Decoder) throws {
    let dto = try StickMotionDTO(from: decoder)
    self.init(
      stick: dto.stick,
      sensitivity: dto.sensitivity,
      verticalSensitivity: dto.verticalSensitivity,
      deadzone: dto.deadzone,
      invertX: dto.invertX,
      invertY: dto.invertY,
      activation: dto.activation,
      gameOutput: dto.gameOutput,
      quadratic: dto.quadratic,
      toggle: dto.toggle,
      smoothOutput: dto.smoothOutput,
      consumeStick: dto.consumeStick)
  }

  func encode(to encoder: Encoder) throws {
    let dto = StickMotionDTO(
      stick: self.stick,
      sensitivity: self.sensitivity,
      verticalSensitivity: self.verticalSensitivity,
      deadzone: self.deadzone,
      invertX: self.invertX,
      invertY: self.invertY,
      activation: self.activation,
      gameOutput: self.gameOutput,
      quadratic: self.quadratic,
      toggle: self.toggle,
      smoothOutput: self.smoothOutput,
      consumeStick: self.consumeStick)
    try dto.encode(to: encoder)
  }
}

extension StickMotion.Side: Codable {}
