struct ShortcutCapture {
  private var previous = 0

  mutating func record(_ buttons: Int, into rule: inout ShortcutRule) {
    var rising = UInt(bitPattern: buttons & ~previous)
    previous = buttons
    let multi = rule.trigger == .sequence || rule.trigger == .chord
    while rising != 0 {
      let index = rising.trailingZeroBitCount
      if !multi {
        rule.buttons = [index]
        return
      }
      if rule.buttons.count < 6 && !rule.buttons.contains(index) { rule.buttons.append(index) }
      rising &= rising - 1
    }
  }
}
