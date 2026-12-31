enum Glyph: String, CaseIterable {
  case one, ps2, ps4, ps5, series, xbox360, n64, gc
  case classic = "device-gamepad"
  case modern = "device-gamepad-2"
  case retro = "device-nintendo"
  case arrows = "device-gamepad-3"

  case joyLeft, joyRight, joyPair, joy2Left, joy2Right, joy2Pair
}
