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

  @TaskLocal static var overrideCatalog: Bundle?

  static var catalog: Bundle {
    if let overrideCatalog { return overrideCatalog }
    let value = UserDefaults.standard.string(forKey: PreferenceKey.language) ?? system.rawValue
    return catalogs[value] ?? Bundle.main
  }
}
