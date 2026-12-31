private struct SettingsDTO: Codable {
  let buttons: [Int]
  let extraButtons: [Int]?
  let percent: [Int]
  let measured: Bool
  let travel: [Int]?
  let vibrationPattern: VibrationPattern?
  let vibrationEnabled: Bool?
  let vibrationStrength: Int?
  let triggerCurve: [Int]?
}

extension Settings: Codable {
  init(from decoder: Decoder) throws {
    let dto = try SettingsDTO(from: decoder)
    self.init(
      buttons: dto.buttons,
      extraButtons: dto.extraButtons,
      percent: dto.percent,
      measured: dto.measured,
      travel: dto.travel,
      vibrationPattern: dto.vibrationPattern,
      vibrationEnabled: dto.vibrationEnabled,
      vibrationStrength: dto.vibrationStrength,
      triggerCurve: dto.triggerCurve)
  }

  func encode(to encoder: Encoder) throws {
    let dto = SettingsDTO(
      buttons: self.buttons,
      extraButtons: self.extraButtons,
      percent: self.percent,
      measured: self.measured,
      travel: self.travel,
      vibrationPattern: self.vibrationPattern,
      vibrationEnabled: self.vibrationEnabled,
      vibrationStrength: self.vibrationStrength,
      triggerCurve: self.triggerCurve)
    try dto.encode(to: encoder)
  }
}
