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
      return [
        AuxiliaryControl(ButtonMarking.agl.rawValue, 0.73, 0.55),
        AuxiliaryControl(ButtonMarking.agr.rawValue, 0.27, 0.55),
      ]
    case (0x045e, 0x02e3), (0x045e, 0x0b00), (0x045e, 0x0b05), (0x045e, 0x0b22):
      return [
        AuxiliaryControl(ButtonMarking.p1.rawValue, 0.32, 0.45),
        AuxiliaryControl(ButtonMarking.p2.rawValue, 0.30, 0.64),
        AuxiliaryControl(ButtonMarking.p3.rawValue, 0.68, 0.45),
        AuxiliaryControl(ButtonMarking.p4.rawValue, 0.70, 0.64),
      ]
    case (0x054c, 0x0df2):
      return [
        AuxiliaryControl(ButtonMarking.l.rawValue, 0.70, 0.56, input: 15),
        AuxiliaryControl(ButtonMarking.r.rawValue, 0.30, 0.56, input: 16),
      ]
    default: return []
    }
  }

  func inputTitle(_ index: Int, legends: [ButtonLegend]) -> String {
    if index >= 10 && vid == 0x054c && (isBluetooth || hid?.extendedLab == 1) {
      switch (pid, index) {
      case (0x0df2, 13): return ButtonMarking.fnl.rawValue
      case (0x0df2, 14): return ButtonMarking.fnr.rawValue
      case (0x0df2, 15): return localized(CommonMessage.leftRear)
      case (0x0df2, 16): return localized(CommonMessage.rightRear)
      case (0x0df2, 12), (0x0ce6, 12): return localized(CommonMessage.microphone)
      case (0x0df2, 11), (0x0ce6, 11), (0x05c4, 11), (0x09cc, 11):
        return localized(CommonMessage.touchpad)
      case (0x0df2, 10), (0x0ce6, 10), (0x05c4, 10), (0x09cc, 10): return ButtonMarking.ps.rawValue
      default: break
      }
    }
    if index == 11 && wiredSeries && self.protocol == .gip { return ButtonMarking.share.rawValue }
    return legends.indices.contains(index) ? legends[index].name : DisplayFormat.button(index)
  }
}
