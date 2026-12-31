import SwiftUI

struct PlacementEditor: View {
  let pad: Pad
  let observed: Int
  @Binding var angle: Angle
  @AppStorage private var positions: Data
  @Binding var draft: ControlPlacement?

  init(pad: Pad, observed: Int, angle: Binding<Angle>, draft: Binding<ControlPlacement?>) {
    self.pad = pad
    self.observed = observed
    _angle = angle
    _draft = draft
    _positions = AppStorage(wrappedValue: Data(), pad.artworkPrefix + ArtworkField.positions)
  }

  var body: some View {
    let controls = Settings.observedExtraButtons(observed)
    let saved = ControlPlacement.read(positions)
    if !controls.isEmpty {
      Menu(localized(LabMessage.placeMarker)) {
        ForEach(controls, id: \.self) { id in
          Button(pad.inputTitle(id, legends: [])) {
            let item =
              saved.first { $0.id == id }
              ?? ControlPlacement(id: id, label: DisplayFormat.button(id), angle: angle)
            angle = item.angle
            draft = item
          }
        }
      }
      if let binding = Binding($draft) {
        HStack {
          Text(DisplayFormat.button(binding.wrappedValue.id))
          TextField(localized(CommonMessage.name), text: binding.label)
          Button(localized(CommonMessage.save)) {
            var entry = binding.wrappedValue
            entry.angle = angle
            positions = ControlPlacement.update(positions, entry: entry, observed: observed)
            draft = nil
          }.disabled(!binding.wrappedValue.valid)
          Button(localized(LabMessage.reset)) {
            positions = ControlPlacement.update(
              positions, entry: binding.wrappedValue, observed: observed, remove: true)
            draft = nil
          }
        }
        Slider(value: binding.x, in: 0.08...0.92) { Text(MotionLabel.x) }
        Slider(value: binding.y, in: 0.08...0.92) { Text(MotionLabel.y) }
      }
    }
  }
}
