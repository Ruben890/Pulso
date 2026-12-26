import SwiftUI

extension Glyph {
  var topImage: NSImage? {
    switch self {
    case .ps2: return NSImage(named: "ShouldersPS2")
    case .ps4: return NSImage(named: "ShouldersPS4")
    case .ps5: return NSImage(named: "ShouldersPlayStation")
    case .series: return NSImage(named: "ShouldersSeries")
    case .xbox360: return NSImage(named: "Shoulders360")
    case .one: return NSImage(named: "ShouldersXbox")
    case .retro: return NSImage(named: "ShouldersSwitch")
    case .gc: return NSImage(named: "ShouldersCube")
    case .n64: return NSImage(named: "Shoulders64")
    case .joyLeft, .joyRight, .joyPair, .joy2Left, .joy2Right, .joy2Pair, .classic, .modern,
      .arrows:
      return nil
    }
  }
}
