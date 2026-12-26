import Foundation

enum AppLanguage: String, CaseIterable {
  case system
  case spanish = "es"
  case english = "en"

  var locale: Locale {
    self == .system ? .autoupdatingCurrent : Locale(identifier: rawValue)
  }

  private static let catalogs: [String: Bundle] = {
    var result = [String: Bundle]()
    for language in allCases where language != .system {
      if let path = Bundle.main.path(forResource: language.rawValue, ofType: "lproj") {
        result[language.rawValue] = Bundle(path: path)
      }
    }
    return result
  }()

  static var catalog: Bundle {
    let value = UserDefaults.standard.string(forKey: "language") ?? system.rawValue
    return catalogs[value] ?? Bundle.main
  }
}

func localized(_ key: String, _ values: CVarArg...) -> String {
  let format = AppLanguage.catalog.localizedString(forKey: key, value: key, table: nil)
  if values.isEmpty { return format }
  return String(format: format, arguments: values)
}
