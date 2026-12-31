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
}
