struct PowerReport {
  private init() {}

  static let arguments = ["-g", "accps"]
  static let entry = "-"
  static let identifier = " (id="
  static let closing: Character = ")"
  static let percent: Character = "%"
}
