import Foundation

func accessoryPowerTests() {
  func xbox(_ id: String) -> Pad {
    Pad(
      id: id, medium: .bluetooth, vid: 1118, pid: 2835, approved: 0,
      product: "Xbox Wireless Controller", serial: id, leftYToRightXPermille: nil,
      protocol: .gamepad)
  }

  let a = xbox("left")
  let b = xbox("right")
  let first = " -Xbox Wireless Controller (id=123)\t79%; "
  let second = " -Xbox Wireless Controller (id=456)\t42%; "
  let both = second + "\n" + first
  var power = AccessoryPower()
  precondition(power.levels(both, devices: [a, b]).isEmpty)
  precondition(power.levels(first, devices: [a]) == [a.id: 79])
  precondition(power.levels(both, devices: [b, a]) == [a.id: 79, b.id: 42])
  precondition(power.levels(second, devices: [b]) == [b.id: 42])
  for row in [
    " -Keyboard (id=456) 80%;", " -Xbox Wireless Controller (id=456) 101%;",
    " -Xbox Wireless Controller (id=456) unknown",
  ] {
    precondition(power.levels(row, devices: [b]).isEmpty)
  }
  var connected = a
  connected.hid = NativeCapabilities(
    buttons: nil, axes: nil, hat: nil, transport: nil, batteryPercent: 77)
  precondition(connected.currentBattery([:]) == 77)
  for value in [77, 50, 0] {
    let row = " - Xbox Wireless Controller (id=123) \(value)%;"
    let live = power.levels(row, devices: [connected])
    precondition(connected.currentBattery(live) == value)
    precondition(b.currentBattery(live) == nil)
  }
  connected.offline = 1
  precondition(connected.currentBattery([a.id: 50]) == nil)
  var readings = ControllerPowerReadings()
  readings.refresh([a.id: 77, b.id: 42])
  readings.record(50, for: a.id)
  precondition(readings.levels == [a.id: 50, b.id: 42])
  readings.refresh([a.id: 77, b.id: 0])
  precondition(readings.levels == [a.id: 50, b.id: 0])
  readings.refresh([a.id: 48])
  precondition(readings.levels == [a.id: 48])
}
