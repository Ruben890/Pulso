func joyConGroupingTests() {
  func unit(_ id: String, _ product: Int) -> Pad {
    Pad(
      id: id, medium: .bluetooth, vid: 0x057e, pid: product, approved: 0,
      product: "Joy-Con", nativeHID: 1, serial: id, leftYToRightXPermille: nil, protocol: .gamepad)
  }
  let left = unit("left", 0x2006)
  let right = unit("right", 0x2007)
  precondition(!JoyConGrouping.available([left]))
  precondition(!JoyConGrouping.available([left, right, unit("other", 0x2006)]))
  precondition(!JoyConGrouping.available([left, unit("left", 0x2007)]))
  precondition(JoyConGrouping.options([left, right], paired: true)[JoyConGrouping.combine] == "1")
  precondition(JoyConGrouping.options([right, left], paired: false)[JoyConGrouping.combine] == "0")
  precondition(JoyConGrouping.options([left, unit("pro", 0x2009)], paired: true).isEmpty)
}
