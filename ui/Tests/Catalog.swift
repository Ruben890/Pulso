import Foundation

func catalogTests() throws {
  let profiles = ProfileCatalog.read(URL(fileURLWithPath: "shared/profiles"))
  guard let item = profiles.first(where: { $0.vid == 8406 && $0.pid == 8204 }),
    let art = item.appearance
  else { throw CocoaError(.fileReadCorruptFile) }
  precondition(
    item.zones == [12, 15] && art.frontPoints.count == 10 && art.shoulderPoints.count == 2)
  precondition(art.theme == .camoBlue)
}

func controllerTests() throws {
  let design = ControllerDesign(version: 1, name: "Xbox Series", model: .series)
  precondition(design.valid)
  let saved = SavedController(id: 1, design: design)
  precondition(saved.pad.defaultGlyph == .series && !saved.pad.editable)
  let decoded = try JSONDecoder().decode(SavedController.self, from: JSONEncoder().encode(saved))
  precondition(decoded.pad == saved.pad)
  precondition(!ControllerDesign(version: 2, name: "Test", model: .one).valid)
  precondition(
    ProfileCatalog.read(URL(fileURLWithPath: "shared/profiles")).contains {
      $0.vid == 1118 && $0.pid == 2834 && $0.appearance?.model == Glyph.series.rawValue
    })
}
