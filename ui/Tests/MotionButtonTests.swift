func motionButtonTests() {
  func pad(_ vendor: Int, _ product: Int, _ transport: Transport = .gamepad) -> Pad {
    Pad(
      id: "motion", medium: transport == .gip ? .usb : .bluetooth, vid: vendor, pid: product,
      approved: 0, product: "", serial: nil, leftYToRightXPermille: nil, protocol: transport)
  }

  let xbox = pad(0x045e, 0x0b13).motionButtonTitles
  precondition(xbox.prefix(8) == ["A", "B", "X", "Y", "LB", "RB", "LS", "RS"])
  precondition(xbox[11] == localized("ui.common.buttonPrefixText") + "12")
  let wired = pad(0x045e, 0x0b12, .gip).motionButtonTitles
  precondition(wired[10] == localized("ui.common.guide") && wired[11] == "Share")
  precondition(pad(0x057e, 0x2009).motionButtonTitles.prefix(4) == ["B", "A", "Y", "X"])
  precondition(pad(0x054c, 0x0ce6).motionButtonTitles[10] == "PS")
}
