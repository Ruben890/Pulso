import Foundation

protocol LocalizedMessage: RawRepresentable, CaseIterable where RawValue == String {}

func localized(_ message: some LocalizedMessage, _ values: CVarArg...) -> String {
  render(message.rawValue, values)
}

func localized(_ key: String, _ values: CVarArg...) -> String {
  render(key, values)
}

private func render(_ key: String, _ values: [CVarArg]) -> String {
  let format = AppLanguage.catalog.localizedString(forKey: key, value: key, table: nil)
  if values.isEmpty { return format }
  return String(format: format, arguments: values)
}
