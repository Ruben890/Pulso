struct DisplayFormat {
  private init() {}

  static let bluetooth = "Bluetooth"
  static let usb = "USB"
  static let space = " "
  static let detail = " · "
  static let rateSeparator = "  ·  "
  static let zero = "0"
  static let confirmation = "OK"
  static let oneDecimal = "%.1f"
  static let twoDecimals = "%.2f"
  static let tilt = "  %.1f° / %.1f°"
  static let sticks = "L %.0f%%   R %.0f%%"
  static let velocity = "X  %+.1f °/s     Y  %+.1f °/s"

  static func percent(_ value: Int) -> String { "\(value)%" }

  static func spacedPercent(_ value: Int) -> String { "\(value) %" }

  static func button(_ index: Int) -> String { "#\(index + 1)" }

  static func mapping(_ source: Int, _ target: Int) -> String {
    button(source) + " → " + button(target)
  }

  static func detailValue(_ value: Int) -> String { detail + String(value) }

  static func directions(_ count: Int) -> String { "   ·   \(count)/4" }

  static func rate(_ value: Int) -> String { "\(value) Hz" }

  static func secondsAgo(_ value: Int) -> String { value == 0 ? "0 s" : "−\(value) s" }

  static func touch(_ point: SIMD2<Int>) -> String { "\(point.x), \(point.y)" }

  static func secondTouch(_ point: SIMD2<Int>) -> String { "2 · " + touch(point) }

  static func angularSpeed(_ value: Int) -> String { "\(value) °/s" }

  static func milliseconds(_ value: Int) -> String { "\(value) ms" }

  static func inputPair(_ x: Int, _ y: Int) -> String { "   \(x)   \(y)" }

  static func degreesDetail(_ value: Int) -> String { detailValue(value) + "°" }
}

struct LanguageName {
  private init() {}

  static let spanish = "Español"
  static let english = "English"
}
