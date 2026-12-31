enum JoyConGrouping {
  static func available(_ pads: [Pad]) -> Bool {
    let devices = pads.filter { NintendoDevice($0)?.joyCon == true }
    guard devices.count == 2, devices[0].id != devices[1].id else { return false }
    let models = Set(devices.compactMap { NintendoDevice($0) })
    return models == [.left, .right] || models == [.left2, .right2]
  }
}
