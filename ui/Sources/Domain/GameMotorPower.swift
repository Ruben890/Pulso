import Foundation

struct GameMotorPower {
  let connection: UInt64
  let percent: Int
  var registration: String? = nil

  static func registry(_ pad: Pad) -> UInt64? {
    guard !pad.isOffline, pad.nativeHID == 1, pad.published != 1, pad.usbMotors == nil,
      !(pad.isBluetooth && pad.editable),
      let token = pad.isBluetooth ? pad.connection : pad.hapticRegistry,
      let id = UInt64(token), id > 0
    else { return nil }
    return id
  }

  static func encode(_ values: [Self]) throws -> String {
    guard values.count <= 16, Set(values.map(\.connection)).count == values.count,
      values.allSatisfy({ $0.connection > 0 && (0...100).contains($0.percent) })
    else { throw CocoaError(.fileReadCorruptFile) }
    return values.map { "\($0.connection),\($0.percent);" }.joined()
  }
}
