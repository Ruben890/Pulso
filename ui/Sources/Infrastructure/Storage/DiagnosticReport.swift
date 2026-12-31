import Foundation

struct DiagnosticReport: Codable {
  struct Permissions: Codable {
    let scope: Scope
    let virtualHidEntitlement: Permission
  }

  struct Interface: Codable {
    let vid: UInt16
    let pid: UInt16
    let transport: Medium
    let `protocol`: InputProtocol
  }

  let schema: Int
  let permissions: Permissions
  let enabledProfiles: UInt32
  let published: UInt32
  let observedInterfaces: [Interface]

  static func sanitized(_ input: Data) throws -> Data {
    guard input.count <= 1024 * 1024 else { throw CocoaError(.fileReadTooLarge) }
    let report = try JSONDecoder().decode(Self.self, from: input)
    guard report.schema == 1 else { throw CocoaError(.fileReadCorruptFile) }
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    return try encoder.encode(report)
  }
}
