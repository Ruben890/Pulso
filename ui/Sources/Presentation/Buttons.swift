import Foundation

struct ButtonLegend: Equatable {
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
    return GlyphMatch.ordered.first { text.contains($0.token) }?.glyph
      ?? (self.protocol == .gip ? .one : .modern)
  }
}

extension Glyph {
  var buttons: [ButtonLegend] { self[keyPath: presentation.buttons] }

  private typealias B = ButtonLegend
  private var xbox: [ButtonLegend] {
    [
      B(ButtonMarking.a.rawValue, SystemSymbol.aCircleFill.rawValue, .green),
      B(ButtonMarking.b.rawValue, SystemSymbol.bCircleFill.rawValue, .red),
      B(ButtonMarking.x.rawValue, SystemSymbol.xCircleFill.rawValue, .blue),
      B(ButtonMarking.y.rawValue, SystemSymbol.yCircleFill.rawValue, .yellow),
    ]
  }
  private var analog: [ButtonLegend] {
    [
      B(ButtonMarking.ls.rawValue, SystemSymbol.lJoystickPressDown.rawValue),
      B(ButtonMarking.rs.rawValue, SystemSymbol.rJoystickPressDown.rawValue),
    ]
  }
  private var bumpers: [ButtonLegend] {
    [
      B(ButtonMarking.lb.rawValue, SystemSymbol.lbRectangleRoundedbottom.rawValue),
      B(ButtonMarking.rb.rawValue, SystemSymbol.rbRectangleRoundedbottom.rawValue),
    ]
  }
  private var start: ButtonLegend {
    B(ButtonMarking.start.rawValue, SystemSymbol.playFill.rawValue)
  }
  private var select: ButtonLegend {
    B(ButtonMarking.select.rawValue, SystemSymbol.rectangleOnRectangle.rawValue)
  }

  var xboxLayout: [ButtonLegend] {
    return xbox + bumpers + analog + [
      B(CommonMessage.menu.rawValue, SystemSymbol.line3Horizontal.rawValue),
      B(CommonMessage.view.rawValue, SystemSymbol.rectangleOnRectangle.rawValue),
    ]
  }

  var xbox360Layout: [ButtonLegend] {
    return xbox + bumpers + analog + [
      start, B(ButtonMarking.back.rawValue, SystemSymbol.backwardFill.rawValue),
      B(CommonMessage.guide.rawValue, SystemSymbol.xboxLogo.rawValue),
    ]
  }

  var playStationLayout: [ButtonLegend] {
    let face = [
      B(CommonMessage.cross.rawValue, SystemSymbol.xmarkCircle.rawValue, .blue),
      B(CommonMessage.circle.rawValue, SystemSymbol.circle.rawValue, .red),
      B(CommonMessage.square.rawValue, SystemSymbol.square.rawValue, .pink),
      B(CommonMessage.triangle.rawValue, SystemSymbol.triangle.rawValue, .green),
    ]
    let options = [
      B(ButtonMarking.options.rawValue, SystemSymbol.line3Horizontal.rawValue),
      B(
        self == .ps5 ? CommonMessage.create.rawValue : CommonMessage.share.rawValue,
        SystemSymbol.squareAndArrowUp.rawValue),
    ]
    return face + [
      B(ButtonMarking.l1.rawValue, SystemSymbol.l1RectangleRoundedbottom.rawValue),
      B(ButtonMarking.r1.rawValue, SystemSymbol.r1RectangleRoundedbottom.rawValue),
      B(ButtonMarking.l3.rawValue, SystemSymbol.lJoystickPressDown.rawValue),
      B(ButtonMarking.r3.rawValue, SystemSymbol.rJoystickPressDown.rawValue),
    ] + (self == .ps2 ? [start, select] : options)
  }

  var gameCubeLayout: [ButtonLegend] {
    return [
      B(ButtonMarking.a.rawValue, SystemSymbol.aCircleFill.rawValue, .green),
      B(ButtonMarking.b.rawValue, SystemSymbol.bCircleFill.rawValue, .red),
      B(ButtonMarking.x.rawValue, SystemSymbol.xCircle.rawValue),
      B(ButtonMarking.y.rawValue, SystemSymbol.yCircle.rawValue),
      B(ButtonMarking.l.rawValue, SystemSymbol.lCircle.rawValue),
      B(ButtonMarking.r.rawValue, SystemSymbol.rCircle.rawValue),
      B(ButtonMarking.z.rawValue, SystemSymbol.zCircle.rawValue, .purple),
      B(ButtonMarking.stickC.rawValue, SystemSymbol.rJoystick.rawValue, .yellow), start,
    ]
  }

  var nintendo64Layout: [ButtonLegend] {
    return [
      B(ButtonMarking.a.rawValue, SystemSymbol.aCircleFill.rawValue, .blue),
      B(ButtonMarking.b.rawValue, SystemSymbol.bCircleFill.rawValue, .green),
      B(ButtonMarking.cLeft.rawValue, SystemSymbol.arrowLeftCircle.rawValue, .yellow),
      B(ButtonMarking.cRight.rawValue, SystemSymbol.arrowRightCircle.rawValue, .yellow),
      B(ButtonMarking.l.rawValue, SystemSymbol.lCircle.rawValue),
      B(ButtonMarking.r.rawValue, SystemSymbol.rCircle.rawValue),
      B(ButtonMarking.cUp.rawValue, SystemSymbol.arrowUpCircle.rawValue, .yellow),
      B(ButtonMarking.cDown.rawValue, SystemSymbol.arrowDownCircle.rawValue, .yellow), start,
      B(ButtonMarking.z.rawValue, SystemSymbol.zCircle.rawValue),
    ]
  }

  var joyLeftLayout: [ButtonLegend] {
    return [
      B(ButtonMarking.down.rawValue, SystemSymbol.arrowDownCircle.rawValue),
      B(ButtonMarking.right.rawValue, SystemSymbol.arrowRightCircle.rawValue),
      B(ButtonMarking.left.rawValue, SystemSymbol.arrowLeftCircle.rawValue),
      B(ButtonMarking.up.rawValue, SystemSymbol.arrowUpCircle.rawValue),
      B(ButtonMarking.l.rawValue, SystemSymbol.lCircle.rawValue),
      B(ButtonMarking.zl.rawValue, SystemSymbol.zlRectangleRoundedtop.rawValue),
      analog[0], B(CommonMessage.captureButton.rawValue, SystemSymbol.square.rawValue),
      B(ButtonMarking.sl.rawValue, SystemSymbol.lSquare.rawValue),
      B(CommonMessage.minus.rawValue, SystemSymbol.minusCircle.rawValue),
    ]
  }

  var switchLayout: [ButtonLegend] {
    return [
      B(ButtonMarking.b.rawValue, SystemSymbol.bCircle.rawValue),
      B(ButtonMarking.a.rawValue, SystemSymbol.aCircle.rawValue),
      B(ButtonMarking.y.rawValue, SystemSymbol.yCircle.rawValue),
      B(ButtonMarking.x.rawValue, SystemSymbol.xCircle.rawValue),
      B(ButtonMarking.l.rawValue, SystemSymbol.lCircle.rawValue),
      B(ButtonMarking.r.rawValue, SystemSymbol.rCircle.rawValue),
    ] + analog + [
      B(CommonMessage.plus.rawValue, SystemSymbol.plusCircle.rawValue),
      B(CommonMessage.minus.rawValue, SystemSymbol.minusCircle.rawValue),
    ]
  }

  var numberedLayout: [ButtonLegend] {
    return (1...10).map {
      B(localized(CommonMessage.buttonPrefixText) + String($0), SystemSymbol.numberedCircle($0))
    }
  }
}

extension Pad {
  var motionButtonTitles: [String] {
    let legends = defaultGlyph.buttons
    return (0..<min(UInt64.bitWidth, max(buttonCount, 12))).map { index in
      if index == 10 && self.protocol == .gip { return localized(CommonMessage.guide) }
      let title = inputTitle(index, legends: legends)
      if title.hasPrefix(DriverProtocol.unnamedButton) {
        return localized(CommonMessage.buttonPrefixText) + String(index + 1)
      }
      return title
    }
  }
}
