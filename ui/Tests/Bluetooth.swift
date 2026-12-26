import Foundation

func bluetoothTests() throws {
  let input = """
    {"id":"bt-42","connection":"42","medium":"bluetooth","vid":1356,"pid":3302,"product":"Pad",
    "protocol":"HID Gamepad","nativeHID":1,"approved":0,"serial":"ABC",
    "hid":{"axes":6,"buttons":12,"transport":"Bluetooth","batteryPercent":74}}
    """
  let device = try JSONDecoder().decode(Pad.self, from: Data(input.utf8))
  precondition(device.isBluetooth && !device.editable && device.batteryLevel == 74)
  precondition(device.hid?.buttons == 12 && device.hid?.axes == 6)
  var usb = device
  usb.medium = .usb
  precondition(usb.registrationKey != device.registrationKey)
  let invalid = input.replacingOccurrences(of: "74", with: "255")
  let unknown = try JSONDecoder().decode(Pad.self, from: Data(invalid.utf8))
  precondition(unknown.batteryLevel == nil)
}
