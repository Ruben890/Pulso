struct AuxiliaryControl: Identifiable {
  let id: String
  var identity: String { input.map { String($0) } ?? id }
  let x, y: Double
  let input: Int?

  init(_ name: String, _ x: Double, _ y: Double, input: Int? = nil) {
    id = name
    self.x = x
    self.y = y
    self.input = input
  }
}

extension Pad {
  var rearControls: [AuxiliaryControl] {
    switch (vid, pid) {
    case (0x20d6, 0x200c):
      return [AuxiliaryControl("AG-L", 0.73, 0.55), AuxiliaryControl("AG-R", 0.27, 0.55)]
    case (0x045e, 0x02e3), (0x045e, 0x0b00), (0x045e, 0x0b05), (0x045e, 0x0b22):
      return [
        AuxiliaryControl("P1", 0.32, 0.45), AuxiliaryControl("P2", 0.30, 0.64),
        AuxiliaryControl("P3", 0.68, 0.45), AuxiliaryControl("P4", 0.70, 0.64),
      ]
    case (0x054c, 0x0df2):
      return [
        AuxiliaryControl("L", 0.70, 0.56, input: 15), AuxiliaryControl("R", 0.30, 0.56, input: 16),
      ]
    default: return []
    }
  }

  func inputTitle(_ index: Int, legends: [ButtonLegend]) -> String {
    if index >= 10 && vid == 0x054c && (isBluetooth || hid?.extendedLab == 1) {
      switch (pid, index) {
      case (0x0df2, 13): return "Fn-L"
      case (0x0df2, 14): return "Fn-R"
      case (0x0df2, 15): return localized("Trasero izquierdo")
      case (0x0df2, 16): return localized("Trasero derecho")
      case (0x0df2, 12), (0x0ce6, 12): return localized("Micrófono")
      case (0x0df2, 11), (0x0ce6, 11), (0x05c4, 11), (0x09cc, 11): return localized("Panel táctil")
      case (0x0df2, 10), (0x0ce6, 10), (0x05c4, 10), (0x09cc, 10): return "PS"
      default: break
      }
    }
    if index == 11 && wiredSeries && self.protocol == .gip { return "Share" }
    return legends.indices.contains(index) ? legends[index].name : "#\(index + 1)"
  }
}
