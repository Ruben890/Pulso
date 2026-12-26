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
    case .classic, .modern, .arrows: return nil
    }
  }
}

extension Glyph {
  var shoulderMarkers: [CGPoint] {
    let left: CGPoint
    switch self {
    case .ps2: left = CGPoint(x: 0.20, y: 0.50)
    case .ps4, .ps5: left = CGPoint(x: 0.19, y: 0.50)
    case .one, .series, .xbox360: left = CGPoint(x: 0.21, y: 0.47)
    case .gc: left = CGPoint(x: 0.21, y: 0.45)
    case .n64, .retro: left = CGPoint(x: 0.20, y: 0.55)
    case .modern, .classic: left = CGPoint(x: 0.20, y: 0.52)
    case .arrows: return []
    }
    return [left, CGPoint(x: 1 - left.x, y: left.y)]
  }
}
