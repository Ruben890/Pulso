import Foundation

enum ShortcutTrigger: String, Codable, CaseIterable {
  case press = "Pulsar"
  case release = "Soltar"
  case hold = "Mantener"
  case doublePress = "Doble pulsación"
  case chord = "Simultáneos"
  case sequence = "En orden"
}

enum ShortcutAction: String, Codable, CaseIterable {
  case vibration = "Alternar vibración"
  case nextProfile = "Siguiente perfil"
  case previousProfile = "Perfil anterior"
  case toggleMotion = "Pausar o reanudar movimiento por stick"
  case gesture = "Ejecutar gesto DSU"
  case recenter = "Centrar vista de movimiento"
}

struct ShortcutRule: Codable, Equatable, Identifiable {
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
}

private struct ShortcutState {
  var start: Int?
  var step = 0
  var next = 0
  var latched = false

  mutating func match(_ rule: ShortcutRule, mask: Int, current: Int, pressed: Int, now: Int) -> Bool
  {
    let down = current & mask
    let rising = pressed & mask
    let elapsed = now - (start ?? now)
    switch rule.trigger {
    case .press: return rising != 0
    case .release:
      if rising != 0 { latched = true }
      if down == 0 && latched {
        latched = false
        return true
      }
    case .hold:
      if rising != 0 { start = now }
      if down == 0 { start = nil }
      if start != nil && elapsed >= rule.window && rising == 0 {
        start = nil
        return true
      }
    case .doublePress:
      if rising != 0 {
        if start != nil && elapsed <= rule.window {
          start = nil
          return true
        }
        start = now
      }
    case .chord:
      if down == 0 {
        start = nil
        latched = false
      }
      if rising != 0 && start == nil { start = now }
      if down == mask && !latched && elapsed <= rule.window {
        latched = true
        return true
      }
    case .sequence:
      guard pressed != 0 else { return false }
      if elapsed > rule.window || pressed != 1 << rule.buttons[step] { step = 0 }
      if pressed == 1 << rule.buttons[step] {
        if step == 0 { start = now }
        step += 1
        if step == rule.buttons.count {
          step = 0
          return true
        }
      }
    }
    return false
  }
}

struct ShortcutEngine {
  private struct Binding {
    let rule: ShortcutRule
    let mask: Int
    var state = ShortcutState()
  }
  private var bindings: [Binding]
  private var previous: Int?
  private var last = 0

  init(_ rules: [ShortcutRule] = []) {
    bindings = rules.prefix(24).filter { $0.valid }.sorted { $0.priority > $1.priority }
      .map { Binding(rule: $0, mask: $0.mask) }
  }

  mutating func sample(_ buttons: Int, milliseconds now: Int) -> [ShortcutAction] {
    guard !bindings.isEmpty, now >= last, now <= Int.max - 5000 else { return [] }
    last = now
    guard let old = previous else {
      if buttons == 0 { previous = 0 }
      return []
    }
    previous = buttons
    var actions = [ShortcutAction]()
    var claimed = 0
    for index in bindings.indices {
      let rule = bindings[index].rule
      let mask = bindings[index].mask
      guard
        bindings[index].state.match(
          rule, mask: mask, current: buttons, pressed: buttons & ~old, now: now),
        claimed & mask == 0
      else { continue }
      if rule.exclusive { claimed |= mask }
      guard now >= bindings[index].state.next else { continue }
      bindings[index].state.next = now + rule.cooldown
      if !actions.contains(rule.action) { actions.append(rule.action) }
    }
    return actions
  }
}
