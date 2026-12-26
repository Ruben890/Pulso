import Foundation

struct BluetoothGameSession {
  let connection: UInt64
  let settings: Settings

  init(device: Pad, settings: Settings) throws {
    guard device.isBluetooth, device.editable, let token = device.connection,
      let id = UInt64(token), id > 0
    else { throw CocoaError(.fileReadCorruptFile) }
    try settings.validate()
    self.connection = id
    self.settings = settings
  }

  private var record: String {
    var curve = settings.triggerCurve ?? TriggerCurve.standard
    if curve.count == 6 { curve.append(0) }
    let travel = settings.travel ?? Array(repeating: 100, count: 8)
    let fields = settings.percent + travel + curve + settings.buttons
    return String(connection) + "," + fields.map(String.init).joined(separator: ",") + ";"
  }

  static func environment(_ sessions: [Self], library: URL) throws -> [String: String] {
    guard !sessions.isEmpty else { return [:] }
    guard sessions.count <= 8, Set(sessions.map(\.connection)).count == sessions.count,
      !library.path.contains(",")
    else { throw CocoaError(.fileReadCorruptFile) }
    let power = sessions.map { "\($0.connection),\($0.settings.motorPower);" }.joined()
    return [
      "SDL3_DYNAMIC_API": library.path, "PULSO_BLE_V1": sessions.map(\.record).joined(),
      "PULSO_HAPTICS_V1": power,
    ]
  }
}
