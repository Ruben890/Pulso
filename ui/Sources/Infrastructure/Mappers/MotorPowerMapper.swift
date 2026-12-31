import Foundation

extension GameMotorPower {
  static func encode(_ values: [Self]) throws -> String {
    guard values.count <= 16, Set(values.map(\.connection)).count == values.count,
      values.allSatisfy({ $0.connection > 0 && (0...100).contains($0.percent) })
    else { throw CocoaError(.fileReadCorruptFile) }
    return values.map { StorageContract.motorRow($0.connection, $0.percent) }.joined()
  }
}
