import Foundation

struct ButtonLegend: Equatable {
  enum Ink { case green, red, blue, yellow, pink, white, purple }
  let name: String
  let symbol: String
  let ink: Ink

  init(_ name: String, _ symbol: String, _ ink: Ink = .white) {
    self.name = localized(name)
    self.symbol = symbol
    self.ink = ink
  }
}

extension Pad {
  var defaultGlyph: Glyph {
    if let visualModel { return visualModel }
    if vid == 0x057e, let device = NintendoDevice(rawValue: pid) {
      switch device {
      case .left: return .joyLeft
      case .right: return .joyRight
      case .left2: return .joy2Left
      case .right2: return .joy2Right
      case .pro, .pro2: return .retro
      }
    }
    if isBluetooth && vid == 0x045e && pid == 0x0b13 { return .series }
    if let name = profile?.appearance?.model, let selection = Glyph(rawValue: name) {
      return selection
    }
    if self.protocol == .xbox { return .xbox360 }
    let text = product.lowercased()
    let candidates: [(String, Glyph)] = [
      ("ps2", .ps2), ("ps4", .ps4), ("ps5", .ps5), ("dualsense", .ps5), ("dualshock 4", .ps4),
      ("dualshock 2", .ps2), ("xbox series", .series),
      ("xbox 360", .xbox360), ("xbox", .one), ("gamecube", .gc), ("nintendo 64", .n64),
      ("switch", .retro),
    ]
    return candidates.first { text.contains($0.0) }?.1 ?? (self.protocol == .gip ? .one : .modern)
  }
}

extension Glyph {
  var buttons: [ButtonLegend] {
    typealias B = ButtonLegend
    let xbox = [
      B("A", "a.circle.fill", .green), B("B", "b.circle.fill", .red),
      B("X", "x.circle.fill", .blue), B("Y", "y.circle.fill", .yellow),
    ]
    let analog = [B("LS", "l.joystick.press.down"), B("RS", "r.joystick.press.down")]
    let bumpers = [B("LB", "lb.rectangle.roundedbottom"), B("RB", "rb.rectangle.roundedbottom")]
    let start = B("Start", "play.fill")
    let select = B("Select", "rectangle.on.rectangle")
    switch self {
    case .one, .series:
      return xbox + bumpers + analog + [
        B("Menú", "line.3.horizontal"), B("Vista", "rectangle.on.rectangle"),
      ]
    case .xbox360:
      return xbox + bumpers + analog + [start, B("Back", "backward.fill"), B("Guía", "xbox.logo")]
    case .ps2, .ps4, .ps5:
      let face = [
        B("Cruz", "xmark.circle", .blue), B("Círculo", "circle", .red),
        B("Cuadrado", "square", .pink), B("Triángulo", "triangle", .green),
      ]
      let options = [
        B("Options", "line.3.horizontal"),
        B(self == .ps5 ? "Crear" : "Compartir", "square.and.arrow.up"),
      ]
      return face + [
        B("L1", "l1.rectangle.roundedbottom"), B("R1", "r1.rectangle.roundedbottom"),
        B("L3", "l.joystick.press.down"), B("R3", "r.joystick.press.down"),
      ] + (self == .ps2 ? [start, select] : options)
    case .gc:
      return [
        B("A", "a.circle.fill", .green), B("B", "b.circle.fill", .red), B("X", "x.circle"),
        B("Y", "y.circle"), B("L", "l.circle"), B("R", "r.circle"), B("Z", "z.circle", .purple),
        B("Stick C", "r.joystick", .yellow), start,
      ]
    case .n64:
      return [
        B("A", "a.circle.fill", .blue), B("B", "b.circle.fill", .green),
        B("C ←", "arrow.left.circle", .yellow), B("C →", "arrow.right.circle", .yellow),
        B("L", "l.circle"), B("R", "r.circle"), B("C ↑", "arrow.up.circle", .yellow),
        B("C ↓", "arrow.down.circle", .yellow), start, B("Z", "z.circle"),
      ]
    case .joyLeft, .joy2Left:
      return [
        B("↓", "arrow.down.circle"), B("→", "arrow.right.circle"), B("←", "arrow.left.circle"),
        B("↑", "arrow.up.circle"), B("L", "l.circle"), B("ZL", "zl.rectangle.roundedtop"),
        analog[0], B("Captura", "square"), B("SL", "l.square"), B("Menos", "minus.circle"),
      ]
    case .retro, .joyRight, .joy2Right, .joyPair, .joy2Pair:
      return [
        B("B", "b.circle"), B("A", "a.circle"), B("Y", "y.circle"), B("X", "x.circle"),
        B("L", "l.circle"), B("R", "r.circle"),
      ] + analog + [B("Más", "plus.circle"), B("Menos", "minus.circle")]
    default:
      return (1...10).map { B("Botón " + String($0), String($0) + ".circle") }
    }
  }
}

extension Pad {
  var motionButtonTitles: [String] {
    let legends = defaultGlyph.buttons
    return (0..<min(UInt64.bitWidth, max(buttonCount, 12))).map { index in
      if index == 10 && self.protocol == .gip { return localized("Guía") }
      let title = inputTitle(index, legends: legends)
      if title.hasPrefix("#") { return localized("Botón ") + String(index + 1) }
      return title
    }
  }
}
