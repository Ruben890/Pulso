func auxiliaryControlTests() {
  func device(_ vid: Int, _ pid: Int) -> Pad {
    Pad(
      id: "test", medium: .bluetooth, vid: vid, pid: pid, approved: 0, product: "", serial: nil,
      leftYToRightXPermille: nil, protocol: .gamepad)
  }

  let power = device(0x20d6, 0x200c)
  precondition(power.rearControls.count == 2 && power.rearControls.allSatisfy { $0.input == nil })
  precondition(device(0x20d6, 0x200d).rearControls.isEmpty)
  precondition(device(0x045e, 0x0b22).rearControls.count == 4)
  precondition(device(0x045e, 0x0b13).rearControls.isEmpty)
  let edge = device(0x054c, 0x0df2)
  precondition(edge.rearControls.compactMap { $0.input } == [15, 16])
  precondition(edge.inputTitle(13, legends: []) == "Fn-L")
  precondition(device(0x054c, 0x0ce6).inputTitle(13, legends: []) == "#14")
}
