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
