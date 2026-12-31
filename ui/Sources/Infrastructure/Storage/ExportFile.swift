import Foundation

struct ExportFile {
  private init() {}

  static let traceName = AppIdentity.name + ".csv"
  static let diagnosticName = AppIdentity.name + ".json"

  static func saveTrace(_ csv: String, to destination: URL) throws {
    try csv.write(to: destination, atomically: true, encoding: .utf8)
  }

  static func saveReport(_ report: Data, to destination: URL) throws {
    try report.write(to: destination, options: .atomic)
  }
}
