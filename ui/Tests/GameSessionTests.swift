import Foundation

func gameSessionTests() throws {
  func session(_ id: String, _ radius: Int) throws -> BluetoothGameSession {
    let pad = Pad(
      id: "bt-" + id, connection: id, medium: .bluetooth, vid: 1118, pid: 2835, approved: 0,
      product: "Xbox", nativeHID: 1, serial: id, leftYToRightXPermille: nil, protocol: .gamepad)
    var settings = Settings()
    settings.percent = [radius, 15]
    settings.vibrationEnabled = id != "41"
    settings.vibrationStrength = 45
    return try BluetoothGameSession(device: pad, settings: settings)
  }

  let first = try session("41", 5)
  let second = try session("42", 22)
  let library = URL(fileURLWithPath: "/Applications/Pulso.app/Contents/Frameworks/PulsoSDL3.dylib")
  var generic = Pad(
    id: "123", hapticRegistry: "314", vid: 1356, pid: 3302, approved: 0, product: "DualSense",
    nativeHID: 1, serial: nil, leftYToRightXPermille: nil, protocol: .gamepad)
  precondition(GameMotorPower.registry(generic) == 314)
  generic.published = 1
  precondition(GameMotorPower.registry(generic) == nil)
  let motor = GameMotorPower(connection: 314, percent: 22)
  let onlyMotors = try BluetoothGameSession.environment([], library: library, motors: [motor])
  precondition(onlyMotors["PULSO_HAPTICS_V1"] == "314,22;" && onlyMotors["PULSO_BLE_V1"] == "")
  precondition((try? GameMotorPower.encode([motor, motor])) == nil)
  precondition((try? GameMotorPower.encode([GameMotorPower(connection: 0, percent: 101)])) == nil)
  let result = try BluetoothGameSession.environment([first, second], library: library)
  precondition(result["PULSO_HAPTICS_V1"] == "41,0;42,45;")
  let suite = UUID().uuidString
  let defaults = UserDefaults(suiteName: suite)!
  defer { defaults.removePersistentDomain(forName: suite) }
  let game = "/Games/Example.app"
  var motion = StickMotion()
  motion.gameOutput = true
  motion.activation = 3
  motion.toggle = true
  let key = StickMotion.key(first.registration, game: game)
  defaults.set(try JSONEncoder().encode(motion), forKey: key)
  let mapped = try BluetoothGameSession.environment(
    [first, second], library: library, game: game, defaults: defaults)
  precondition(mapped["PULSO_STICK_V1"] == "41,1,180,12,8,3;")
  let extra = GameMotorPower(connection: 77, percent: 100, registration: "second-device")
  defaults.set(
    try JSONEncoder().encode(motion), forKey: StickMotion.key("second-device", game: game))
  let mixed = try BluetoothGameSession.environment(
    [first], library: library, motors: [extra], game: game, defaults: defaults)
  precondition(mixed["PULSO_STICK_V1"] == "41,1,180,12,8,3;77,1,180,12,8,3;")
  let other = try BluetoothGameSession.environment(
    [first, second], library: library, game: "Other", defaults: defaults)
  precondition(other["PULSO_STICK_V1"] == "")
  let data = result["PULSO_BLE_V1"]!
  precondition(data.hasPrefix("41,5,15,") && data.contains(";42,22,15,"))
  precondition(data.split(separator: ";").allSatisfy { $0.split(separator: ",").count == 28 })
  precondition((try? BluetoothGameSession.environment([first, first], library: library)) == nil)
}
