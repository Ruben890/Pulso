struct ShortcutState {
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
    case .release: return release(down: down, rising: rising)
    case .hold: return hold(rule: rule, down: down, rising: rising, now: now, elapsed: elapsed)
    case .doublePress: return doublePress(rule: rule, rising: rising, now: now, elapsed: elapsed)
    case .chord:
      return chord(rule: rule, mask: mask, down: down, rising: rising, now: now, elapsed: elapsed)
    case .sequence: return sequence(rule: rule, pressed: pressed, now: now, elapsed: elapsed)
    }
  }

  private mutating func release(down: Int, rising: Int) -> Bool {
    if rising != 0 { latched = true }
    if down == 0 && latched {
      latched = false
      return true
    }
    return false
  }

  private mutating func hold(rule: ShortcutRule, down: Int, rising: Int, now: Int, elapsed: Int)
    -> Bool
  {
    if rising != 0 { start = now }
    if down == 0 { start = nil }
    if start != nil && elapsed >= rule.window && rising == 0 {
      start = nil
      return true
    }
    return false
  }

  private mutating func doublePress(rule: ShortcutRule, rising: Int, now: Int, elapsed: Int) -> Bool
  {
    if rising != 0 {
      if start != nil && elapsed <= rule.window {
        start = nil
        return true
      }
      start = now
    }
    return false
  }

  private mutating func chord(
    rule: ShortcutRule, mask: Int, down: Int, rising: Int, now: Int, elapsed: Int
  ) -> Bool {
    if down == 0 {
      start = nil
      latched = false
    }
    if rising != 0 && start == nil { start = now }
    if down == mask && !latched && elapsed <= rule.window {
      latched = true
      return true
    }
    return false
  }

  private mutating func sequence(rule: ShortcutRule, pressed: Int, now: Int, elapsed: Int) -> Bool {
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
    return false
  }
}
