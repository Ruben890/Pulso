import Foundation

struct ShortcutRule: Equatable, Identifiable {
  var id = UUID()
  var buttons = [Int]()
  var trigger = ShortcutTrigger.press
  var action = ShortcutAction.vibration
  var window = 350
  var cooldown = 500
  var exclusive = true
  var priority = 0

  var valid: Bool {
    let multi = trigger == .sequence || trigger == .chord
    return (multi ? (2...6) : (1...1)).contains(buttons.count)
      && buttons.allSatisfy { (0..<64).contains($0) }
      && Set(buttons).count == buttons.count && (50...3000).contains(window)
      && (0...5000).contains(cooldown) && (0...9).contains(priority)
  }

  var mask: Int { buttons.reduce(0) { $0 | (1 << $1) } }

  func conflicts(with other: Self) -> Bool {
    trigger == other.trigger
      && (trigger == .sequence ? buttons == other.buttons : mask == other.mask)
  }

  func overlaps(_ other: Self) -> Bool {
    id != other.id && valid && other.valid && mask & other.mask != 0
  }

  static func validSet(_ rules: [ShortcutRule]) -> Bool {
    guard rules.count <= 24, rules.allSatisfy({ $0.valid }),
      Set(rules.map { $0.id }).count == rules.count
    else { return false }
    return !rules.indices.contains { index in
      rules.prefix(index).contains { $0.conflicts(with: rules[index]) }
    }
  }
}
