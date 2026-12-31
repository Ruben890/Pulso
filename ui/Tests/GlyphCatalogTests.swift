import Foundation

func glyphCatalogTests() {
  precondition(Set(GlyphPresentation.catalog.keys) == Set(Glyph.allCases))
  let assets = Glyph.allCases.compactMap { $0.presentation.shoulders }
  precondition(Set(assets) == Set(ShoulderAsset.allCases) && assets.count == 9)
  for asset in assets {
    precondition(FileManager.default.fileExists(atPath: "ui/Assets/\(asset.rawValue).png"))
  }
  for glyph in Glyph.allCases {
    precondition(!glyph.buttons.isEmpty && !glyph.frontMarkers.isEmpty)
    precondition(glyph.shoulderMarkers.count == 2)
  }
  precondition(Glyph.classic.label == "Clásico" && Glyph.arrows.label == "Cruceta")
  AppLanguage.$overrideCatalog.withValue(resourceBundle("en")) {
    precondition(Glyph.classic.label == "Classic" && Glyph.arrows.label == "D-pad")
  }
}
