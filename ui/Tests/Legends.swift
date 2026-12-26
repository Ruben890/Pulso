func legendTests() {
  precondition(
    Glyph.one.buttons.map(\.name) == ["A", "B", "X", "Y", "LB", "RB", "LS", "RS", "Menú", "Vista"])
  precondition(Glyph.ps5.buttons[4].name == "L1" && Glyph.ps4.buttons[5].name == "R1")
  precondition(Glyph.ps2.buttons[0].symbol == "xmark.circle")
  precondition(Glyph.gc.buttons[6].name == "Z" && Glyph.n64.buttons[2].name == "C ←")
  precondition(Glyph.retro.buttons[0].name == "B")
  precondition(Glyph.one.frontMarkers[1]?.center.x == 0.81)
  precondition(Glyph.one.frontMarkers[1]?.center.y == 0.345)
  for glyph in Glyph.allCases {
    precondition(glyph.shoulderMarkers.count == 2)
    for (index, marker) in glyph.frontMarkers {
      precondition(glyph.buttons.indices.contains(index) && ![4, 5].contains(index))
      precondition((0...1).contains(marker.center.x) && (0...1).contains(marker.center.y))
    }
    precondition(glyph.buttons.allSatisfy { !$0.symbol.isEmpty && !$0.name.isEmpty })
  }
}
