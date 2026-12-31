import Foundation

extension StickMotion {
  static func key(_ registration: String, game: String) -> String {
    PreferenceKey.stickMotion + registration + "." + Data(game.utf8).base64EncodedString()
  }
}
