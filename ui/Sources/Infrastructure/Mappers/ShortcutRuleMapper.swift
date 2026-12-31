import Foundation

extension ShortcutTrigger: Codable {}

extension ShortcutAction: Codable {}

private struct ShortcutRuleDTO: Codable {
  let id: UUID
  let buttons: [Int]
  let trigger: ShortcutTrigger
  let action: ShortcutAction
  let window: Int
  let cooldown: Int
  let exclusive: Bool
  let priority: Int
}

extension ShortcutRule: Codable {
  init(from decoder: Decoder) throws {
    let dto = try ShortcutRuleDTO(from: decoder)
    self.init(
      id: dto.id,
      buttons: dto.buttons,
      trigger: dto.trigger,
      action: dto.action,
      window: dto.window,
      cooldown: dto.cooldown,
      exclusive: dto.exclusive,
      priority: dto.priority)
  }

  func encode(to encoder: Encoder) throws {
    let dto = ShortcutRuleDTO(
      id: self.id,
      buttons: self.buttons,
      trigger: self.trigger,
      action: self.action,
      window: self.window,
      cooldown: self.cooldown,
      exclusive: self.exclusive,
      priority: self.priority)
    try dto.encode(to: encoder)
  }
}
