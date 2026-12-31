struct GlyphPresentation {
  let label: String
  let layout: ButtonLayout
  let buttons: KeyPath<Glyph, [ButtonLegend]>
  let shoulders: ShoulderAsset?

  static let catalog: [Glyph: Self] = [
    .joyLeft: Self(
      label: "Joy-Con L", layout: .joyLeft, buttons: \Glyph.joyLeftLayout, shoulders: nil),
    .joyRight: Self(
      label: "Joy-Con R", layout: .joyRight, buttons: \Glyph.switchLayout, shoulders: nil),
    .joyPair: Self(
      label: "Joy-Con L + R", layout: .joyPair, buttons: \Glyph.switchLayout, shoulders: nil),
    .joy2Left: Self(
      label: "Joy-Con 2 L", layout: .joyLeft, buttons: \Glyph.joyLeftLayout, shoulders: nil),
    .joy2Right: Self(
      label: "Joy-Con 2 R", layout: .joyRight, buttons: \Glyph.switchLayout, shoulders: nil),
    .joy2Pair: Self(
      label: "Joy-Con 2 L + R", layout: .joyPair, buttons: \Glyph.switchLayout, shoulders: nil),
    .one: Self(label: "Xbox One", layout: .one, buttons: \Glyph.xboxLayout, shoulders: .one),
    .ps2: Self(label: "PS2", layout: .ps2, buttons: \Glyph.playStationLayout, shoulders: .ps2),
    .ps4: Self(label: "PS4", layout: .ps4, buttons: \Glyph.playStationLayout, shoulders: .ps4),
    .ps5: Self(label: "PS5", layout: .ps5, buttons: \Glyph.playStationLayout, shoulders: .ps5),
    .series: Self(
      label: "Xbox Series", layout: .series, buttons: \Glyph.xboxLayout, shoulders: .series),
    .xbox360: Self(
      label: "Xbox 360", layout: .xbox360, buttons: \Glyph.xbox360Layout, shoulders: .xbox360),
    .n64: Self(
      label: "Nintendo 64", layout: .n64, buttons: \Glyph.nintendo64Layout, shoulders: .n64),
    .gc: Self(label: "GameCube", layout: .gc, buttons: \Glyph.gameCubeLayout, shoulders: .gc),
    .modern: Self(
      label: "Universal", layout: .modern, buttons: \Glyph.numberedLayout, shoulders: nil),
    .classic: Self(
      label: CommonMessage.classic.rawValue, layout: .classic, buttons: \Glyph.numberedLayout,
      shoulders: nil),
    .retro: Self(label: "Switch", layout: .retro, buttons: \Glyph.switchLayout, shoulders: .retro),
    .arrows: Self(
      label: CommonMessage.dPad.rawValue, layout: .arrows, buttons: \Glyph.numberedLayout,
      shoulders: nil),
  ]
}

extension Glyph {
  var presentation: GlyphPresentation {
    guard let entry = GlyphPresentation.catalog[self] else {
      preconditionFailure("Missing glyph presentation")
    }
    return entry
  }
}
