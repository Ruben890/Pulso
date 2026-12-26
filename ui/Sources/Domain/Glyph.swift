import Foundation

enum Glyph: String, CaseIterable, Codable {
  case one, ps2, ps4, ps5, series, xbox360, n64, gc
  case classic = "device-gamepad"
  case modern = "device-gamepad-2"
  case retro = "device-nintendo"
  case arrows = "device-gamepad-3"

  case joyLeft, joyRight, joyPair, joy2Left, joy2Right, joy2Pair

  var label: String {
    switch self {
    case .joyLeft: "Joy-Con L"
    case .joyRight: "Joy-Con R"
    case .joyPair: "Joy-Con L + R"
    case .joy2Left: "Joy-Con 2 L"
    case .joy2Right: "Joy-Con 2 R"
    case .joy2Pair: "Joy-Con 2 L + R"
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
