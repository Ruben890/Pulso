import Foundation

struct BluetoothGameSession {
  let connection: UInt64
  let registration: String
  let settings: Settings

  init(device: Pad, settings: Settings) throws {
    guard device.isBluetooth, device.editable, let token = device.connection,
      let id = UInt64(token), id > 0
    else { throw CocoaError(.fileReadCorruptFile) }
    try settings.validate()
    self.registration = device.registrationKey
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

  static func environment(
    _ sessions: [Self], library: URL, motors: [GameMotorPower] = [], game: String = "",
    pausedMotion: Set<String> = [], defaults: UserDefaults = .standard
  ) throws -> [String: String] {
    guard !sessions.isEmpty || !motors.isEmpty else { return [:] }
    guard sessions.count <= 8, Set(sessions.map(\.connection)).count == sessions.count,
      !library.path.contains(",")
    else { throw CocoaError(.fileReadCorruptFile) }
    let power = try GameMotorPower.encode(
      sessions.map {
        GameMotorPower(connection: $0.connection, percent: $0.settings.motorPower)
      } + motors)
    let inputs =
      sessions.map {
        GameMotorPower(
          connection: $0.connection, percent: $0.settings.motorPower, registration: $0.registration)
      } + motors
    let motion = inputs.map { session -> String in
      guard let registration = session.registration, !pausedMotion.contains(registration) else {
        return ""
      }
      let key = StickMotion.key(registration, game: game)
      let fallback = StickMotion.key(registration, game: "")
      guard let data = defaults.data(forKey: key) ?? defaults.data(forKey: fallback),
        let options = try? JSONDecoder().decode(StickMotion.self, from: data)
      else { return "" }
      return options.record(connection: session.connection)
    }.joined()
    return [
      "PULSO_STICK_V1": motion,
      "SDL3_DYNAMIC_API": library.path, "PULSO_BLE_V1": sessions.map(\.record).joined(),
      "PULSO_HAPTICS_V1": power,
    ]
  }
}
