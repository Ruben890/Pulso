import Foundation

func bluetoothTests() throws {
  precondition(BatteryReading.percent(0.73) == 73 && BatteryReading.percent(.nan) == nil)
  precondition(BatteryReading.level(Data([0])) == 0 && BatteryReading.level(Data([100])) == 100)
  precondition(
    BatteryReading.level(Data([101])) == nil && BatteryReading.level(Data([1, 2])) == nil)
  let input = """
    {"id":"bt-42","connection":"42","medium":"bluetooth","vid":1356,"pid":3302,"product":"Pad",
    "protocol":"HID Gamepad","nativeHID":1,"approved":0,"serial":"ABC",
    "hid":{"axes":6,"buttons":12,"transport":"Bluetooth","batteryPercent":74}}
    """
  let device = try JSONDecoder().decode(Pad.self, from: Data(input.utf8))
  precondition(device.isBluetooth && !device.editable && device.batteryLevel == 74)
  precondition(device.hid?.buttons == 12 && device.hid?.axes == 6)
  precondition(device.arguments(for: .lab) == ["bluetooth", "lab", "42"])
  let xboxData = input.replacingOccurrences(of: "1356", with: "1118").replacingOccurrences(
    of: "3302", with: "2835")
  let xbox = try JSONDecoder().decode(Pad.self, from: Data(xboxData.utf8))
  precondition(xbox.editable && xbox.key == "1118-2835-bt-414243")
  precondition(xbox.arguments(for: .circle) == ["bluetooth", "circle", "42"])
  var usb = device
  usb.medium = .usb
  usb.hapticRegistry = "71"
  precondition(usb.arguments(for: .lab) == ["test", "--device", usb.id])
  usb.hid?.extendedLab = 1
  precondition(usb.arguments(for: .lab) == ["native", "lab", "71"])
  precondition(device.menuConnection == localized("ui.common.bluetoothConnected"))
  precondition(usb.menuConnection == localized("ui.common.usbConnected"))
  var offlinePad = device
  offlinePad.offline = 1
  precondition(offlinePad.menuConnection == localized("ui.common.disconnected"))
  precondition(usb.registrationKey != device.registrationKey)
  let invalid = input.replacingOccurrences(of: "74", with: "255")
  let unknown = try JSONDecoder().decode(Pad.self, from: Data(invalid.utf8))
  precondition(unknown.batteryLevel == nil)
  let paired = """
    {"id":"paired-1","medium":"bluetooth","vid":1118,"pid":2835,"product":"Xbox Wireless Controller",
    "protocol":"Paired","offline":1,"approved":0}
    """
  let saved = try JSONDecoder().decode(Pad.self, from: Data(paired.utf8))
  precondition(saved.isOffline && saved.isBluetooth && !saved.editable && saved.batteryLevel == nil)
}
