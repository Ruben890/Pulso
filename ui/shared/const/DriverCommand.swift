struct DriverCommand {
  private init() {}

  static let appExtension = "app"
  static let executable = "controllerctl"
  private static let wireless = "bluetooth"
  private static let native = "native"
  private static let deviceFlag = "--device"
  private static let json = "--json"
  static let remembered = ["paired", json, "--all"]
  static let scan = ["devices", json, "--identified", "--bluetooth"]
  static let diagnostics = ["export-diagnostics"]
  static let check = ["--check"]
  static let sonyPulse = [native, "sony-pulse"]
  static let bluetoothPulse = [wireless, "pulse"]

  private static func bluetooth(_ action: String, _ id: String) -> [String] {
    [wireless, action, id]
  }

  static func reading(_ reading: Pad.Reading, connection: String) -> [String] {
    bluetooth(reading.rawValue, connection)
  }

  static func reading(_ reading: Pad.Reading, deviceID: String) -> [String] {
    device(reading.rawValue, deviceID)
  }

  static func motion(_ action: Motion, _ id: String) -> [String] {
    bluetooth(action.rawValue, id)
  }

  static func nativeLab(_ id: String) -> [String] {
    [native, Pad.Reading.lab.rawValue, id]
  }

  private static func device(_ command: String, _ id: String) -> [String] {
    [command, deviceFlag, id]
  }

  static func test(_ id: String) -> [String] {
    device("test", id)
  }

  static func share(_ id: String) -> [String] {
    device("share", id)
  }

  static func usbPulse(_ parameters: [String], _ id: String) -> [String] {
    ["usb-pulse"] + parameters + [deviceFlag, id]
  }

  static let haptics = "pulso-haptics"
}
