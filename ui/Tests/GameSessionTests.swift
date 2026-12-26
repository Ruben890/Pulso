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
  let result = try BluetoothGameSession.environment([first, second], library: library)
  precondition(result["PULSO_HAPTICS_V1"] == "41,0;42,45;")
  let data = result["PULSO_BLE_V1"]!
  precondition(data.hasPrefix("41,5,15,") && data.contains(";42,22,15,"))
  precondition(data.split(separator: ";").allSatisfy { $0.split(separator: ",").count == 28 })
  precondition((try? BluetoothGameSession.environment([first, first], library: library)) == nil)
}
