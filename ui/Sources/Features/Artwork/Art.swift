import SwiftUI

struct Art: View {
  let pad: Pad
  let store: AppearanceStore
  @AppStorage private var icon: String
  let editor: Bool
  let compact: Bool

  init(_ pad: Pad, editor: Bool = false, angle: Angle = .front, compact: Bool = false) {
    self.compact = compact
    self.pad = pad
    let location = AppearanceStore(pad: pad, angle: angle)
    store = location
    self.editor = editor
    let key = location.prefix
    _icon = AppStorage(
      wrappedValue: pad.defaultGlyph.rawValue, key + ArtworkField.icon.rawValue)
  }

  var selected: Glyph { Glyph(rawValue: icon) ?? pad.defaultGlyph }

  var body: some View {
    if editor {
      FinishEditor(pad: pad, model: $icon)
    } else {
      ReferenceImage(pad: pad, model: selected, angle: store.angle, compact: compact)
    }
  }

}
