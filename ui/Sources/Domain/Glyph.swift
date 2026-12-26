import Foundation

enum Glyph: String, CaseIterable, Codable {
  case one, ps2, ps4, ps5, series, xbox360, n64, gc
  case classic = "device-gamepad"
  case modern = "device-gamepad-2"
  case retro = "device-nintendo"
  case arrows = "device-gamepad-3"

  var label: String {
    switch self {
    case .one: "Xbox One"
    case .ps2: "PS2"
    case .ps4: "PS4"
    case .ps5: "PS5"
    case .series: "Xbox Series"
    case .xbox360: "Xbox 360"
    case .n64: "Nintendo 64"
    case .gc: "GameCube"
    case .modern: "Universal"
    case .classic: localized("Clásico")
    case .retro: "Switch"
    case .arrows: localized("Cruceta")
    }
  }

}
