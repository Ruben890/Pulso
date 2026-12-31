import Foundation

struct ControllerDesign {
  let version: Int
  let name: String
  let model: Glyph

  var valid: Bool {
    version == 1 && (1...100).contains(name.count)
      && name == name.trimmingCharacters(in: .whitespacesAndNewlines)
      && name.rangeOfCharacter(from: .controlCharacters) == nil
  }
}

struct SavedController: Identifiable {
  let id: Int
  let design: ControllerDesign

  var pad: Pad {
    Pad(
      id: ProfilePath.savedPrefix + String(id), vid: -2, pid: id, approved: 0, product: design.name,
      serial: nil,
      leftYToRightXPermille: nil, protocol: .gamepad, visualModel: design.model)
  }
}
