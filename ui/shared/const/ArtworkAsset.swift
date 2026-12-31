struct ArtworkAsset {
  private init() {}

  static let classic = "Classic"
  static let universal = "Universal"
  static let dpad = "Dpad"
  static let retro = "Switch"
  static let thumbnail = "SmallViews"
  static let full = "Views"
  static let hexColor = "#%06X"
  static let directions = ["▲", "▶", "▼", "◀"]
  static let face = ["X", "A", "B", "Y"]
  static let questionMark = ["011110", "110011", "000011", "001110", "001100", "000000", "001100"]
  static let pixel: Character = "1"

  static func cacheKey(
    _ asset: String, _ angle: Angle, _ shell: Int, _ grip: Int, _ theme: ControllerTheme?
  ) -> String {
    [
      asset, angle.suffix, String(shell), String(grip), theme?.pattern.rawValue ?? "",
      theme?.accent ?? "", String(theme?.opacity ?? 100),
    ].joined(separator: "-")
  }
}
