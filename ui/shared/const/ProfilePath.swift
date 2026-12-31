struct ProfilePath {
  private init() {}

  static let catalog = "compatibility"
  static let support = "Library/Application Support/UDC"
  static let local = "Local"
  static let drafts = "Drafts"
  static let fileExtension = "json"
  static let suffix = "." + fileExtension
  static let separator: Character = "-"
  static let extensionSeparator: Character = "."
  static let bluetooth = "bt"
  static let wirelessPrefix = bluetooth + "-"
  static let wirelessSeparator = "-" + wirelessPrefix
  static let portPrefix = "port-"
  static let localPrefix = "local-"
  static let seriesModel = "1118-2835-"
  static let seriesWireless = seriesModel + wirelessPrefix
  static let transportLink = "controller.link."
  static let serialByteLimit = 100
  static let portLength = 1...20
  static let encodedLength = 1...200
  static let hexFormat = "%02x"

  static let savedPrefix = "saved-"

  static func modelPrefix(_ vid: Int, _ pid: Int) -> String {
    String(vid) + String(separator) + String(pid) + String(separator)
  }
}
