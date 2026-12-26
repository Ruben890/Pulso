import SwiftUI

struct RenameController: View {
  let device: Pad
  let save: (String) -> Void
  @Environment(\.dismiss) private var dismiss
  @State private var name: String
  let reserved: [String]

  init(device: Pad, reserved: [String] = [], save: @escaping (String) -> Void) {
    self.device = device
    self.reserved = reserved
    self.save = save
    _name = State(initialValue: device.title)
  }

  var body: some View {
    let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
    let duplicate = reserved.contains { $0.localizedCaseInsensitiveCompare(clean) == .orderedSame }
    VStack(alignment: .leading, spacing: 14) {
      Text(localized("Cambiar nombre")).font(.title2.bold())
      if let brand = device.brand { Text(brand).font(.headline).foregroundStyle(.secondary) }
      TextField(device.detectedTitle, text: $name).textFieldStyle(.roundedBorder)
        .accessibilityLabel(localized("Nombre"))
      if duplicate { Text(localized("Ese nombre ya está en uso.")).foregroundStyle(.orange) }
      HStack {
        Button(localized("Restaurar")) { name = device.detectedTitle }
        Spacer()
        Button {
          dismiss()
        } label: {
          Text(localized("Cancelar")).frame(minWidth: 64)
        }.keyboardShortcut(.cancelAction)
        Button {
          save(clean)
          dismiss()
        } label: {
          Text(localized("Guardar")).frame(minWidth: 64)
        }.keyboardShortcut(.defaultAction).disabled(
          duplicate
            || (device.visualModel != nil
              && !ControllerDesign(version: 1, name: clean, model: device.defaultGlyph).valid)
        )
      }
    }.padding(22).frame(width: 460)
  }
}
