import Foundation

func resourceBundle(_ language: String) -> Bundle {
  let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
  let url = root.appendingPathComponent("ui/Resources/\(language).lproj")
  guard let bundle = Bundle(url: url) else { preconditionFailure("Missing language bundle") }
  return bundle
}

let testCatalog = resourceBundle("es")

private func translations(_ bundle: Bundle) throws -> [String: String] {
  guard let file = bundle.url(forResource: "Localizable", withExtension: "strings") else {
    preconditionFailure("Missing localization table")
  }
  let data = try Data(contentsOf: file)
  return try PropertyListDecoder().decode([String: String].self, from: data)
}

func localizationTests() throws {
  let spanish = try translations(testCatalog)
  let english = try translations(resourceBundle("en"))
  precondition(spanish.keys == english.keys)
  AppLanguage.$overrideCatalog.withValue(resourceBundle("en")) {
    precondition(localized(CommonMessage.bluetoothConnected) == "Bluetooth connected")
    precondition(LabResult.drift(7).text == "Last measurement · 7 % drift at rest")
  }
  precondition(localized(CommonMessage.bluetoothConnected) == "Bluetooth conectado")
  precondition(spanish["ui.common.bluetoothConnected"] == "Bluetooth conectado")
  precondition(english["ui.common.bluetoothConnected"] == "Bluetooth connected")
  let format = try NSRegularExpression(pattern: #"%(?:[0-9]+\$)?(?:\.[0-9]+)?(?:ld|d|f|@|%)"#)

  func placeholders(_ text: String) -> [String] {
    let source = text as NSString
    return format.matches(in: text, range: NSRange(location: 0, length: source.length)).map {
      source.substring(with: $0.range)
    }
  }

  for (key, value) in spanish {
    guard let translation = english[key], !translation.isEmpty else { preconditionFailure(key) }
    precondition(placeholders(value) == placeholders(translation), key)
  }
  for key in ArtworkMessage.allCases { precondition(spanish[key.rawValue] != nil, key.rawValue) }
  for key in BluetoothMessage.allCases { precondition(spanish[key.rawValue] != nil, key.rawValue) }
  for key in CalibrationMessage.allCases {
    precondition(spanish[key.rawValue] != nil, key.rawValue)
  }
  for key in CommonMessage.allCases { precondition(spanish[key.rawValue] != nil, key.rawValue) }
  for key in LabMessage.allCases { precondition(spanish[key.rawValue] != nil, key.rawValue) }
  for key in LauncherMessage.allCases { precondition(spanish[key.rawValue] != nil, key.rawValue) }
  for key in LibraryMessage.allCases { precondition(spanish[key.rawValue] != nil, key.rawValue) }
  for key in MappingMessage.allCases { precondition(spanish[key.rawValue] != nil, key.rawValue) }
  for key in MenuBarMessage.allCases { precondition(spanish[key.rawValue] != nil, key.rawValue) }
  for key in MotionMessage.allCases { precondition(spanish[key.rawValue] != nil, key.rawValue) }
  for key in PreferencesMessage.allCases {
    precondition(spanish[key.rawValue] != nil, key.rawValue)
  }
  for key in PreviewMessage.allCases { precondition(spanish[key.rawValue] != nil, key.rawValue) }
  for key in ProfilesMessage.allCases { precondition(spanish[key.rawValue] != nil, key.rawValue) }
}
