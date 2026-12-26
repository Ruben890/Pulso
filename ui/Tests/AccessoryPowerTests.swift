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
}
