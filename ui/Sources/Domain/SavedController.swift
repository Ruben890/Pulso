import Foundation

struct ControllerDesign: Codable {
  let version: Int
  let name: String
  let model: Glyph

  var valid: Bool {
    version == 1 && (1...36).contains(name.count)
      && name == name.trimmingCharacters(in: .whitespacesAndNewlines)
      && name.rangeOfCharacter(from: .controlCharacters) == nil
  }

  static func read(_ data: Data) throws -> Self {
    guard data.count <= 16384, let design = try? JSONDecoder().decode(Self.self, from: data),
      design.valid
    else { throw CocoaError(.fileReadCorruptFile) }
    return design
  }
}

struct SavedController: Codable, Identifiable {
  let id: Int
  let design: ControllerDesign

  var pad: Pad {
    Pad(
      id: "saved-\(id)", vid: -2, pid: id, approved: 0, product: design.name, serial: nil,
      leftYToRightXPermille: nil, protocol: .gamepad, visualModel: design.model)
  }
}
