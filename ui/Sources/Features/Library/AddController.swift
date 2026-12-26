import SwiftUI

struct AddController: View {
  let existing: [SavedController]
  let save: (ControllerDesign) -> Void
  @Environment(\.dismiss) private var dismiss
  @State private var editedName: String?
  @State private var usbNames: [String: String] = [:]

  private var suggestedName: String {
    if hub.available.count == 1, let device = hub.available.first {
      return usbNames[device.id] ?? device.title
    }
    return model?.label ?? ""
  }

  private func usbName(_ device: Pad) -> Binding<String> {
    Binding(get: { usbNames[device.id] ?? device.title }, set: { usbNames[device.id] = $0 })
  }

  @State private var model: Glyph?
  @EnvironmentObject private var hub: Hub

  private var design: ControllerDesign {
    let model = model ?? .modern
    let trimmed = (editedName ?? suggestedName).trimmingCharacters(in: .whitespacesAndNewlines)
    return ControllerDesign(version: 1, name: trimmed, model: model)
  }

  var body: some View {
    let duplicate = existing.contains {
      $0.design.name.localizedCaseInsensitiveCompare(design.name) == .orderedSame
    }
    VStack(alignment: .leading, spacing: 16) {
      Text(localized("Añadir mando")).font(.title.bold())
      Text(localized("Detectados por USB")).font(.headline)
      if hub.available.isEmpty {
        Text(localized("No hay mandos nuevos conectados.")).foregroundStyle(.secondary)
      } else {
        ScrollView {
          ForEach(hub.available) { device in
            HStack {
              Image(systemName: "gamecontroller")
              VStack(alignment: .leading, spacing: 4) {
                if let brand = device.brand { Text(brand).font(.headline) }
                TextField(localized("Nombre"), text: usbName(device)).textFieldStyle(.roundedBorder)
                  .accessibilityLabel(localized("Nombre") + " · " + device.title)
              }
              Spacer()
              Button(localized("Añadir")) {
                hub.register(device, name: usbName(device).wrappedValue)
              }.buttonStyle(.borderedProminent)
            }.padding(.vertical, 4)
          }
        }.frame(height: min(210, CGFloat(hub.available.count) * 68))
      }
      Divider()
      Text(localized("Diseño sin conexión")).font(.headline)
      Picker(localized("Modelo"), selection: $model) {
        Text(localized("Elige un modelo")).tag(nil as Glyph?)
        ForEach(Glyph.allCases, id: \.self) { Text($0.label).tag(Optional($0)) }
      }
      LabeledContent(localized("Nombre")) {
        TextField("", text: Binding(get: { editedName ?? suggestedName }, set: { editedName = $0 }))
          .textFieldStyle(.roundedBorder)
          .accessibilityLabel(localized("Nombre"))
      }
      if model != nil && (duplicate || !design.valid) {
        Text(localized("Usa un nombre único de hasta 100 caracteres.")).foregroundStyle(.secondary)
      }
      Divider()
      HStack {
        Spacer()
        Button(localized("Cancelar")) { dismiss() }.keyboardShortcut(.cancelAction)
        Button(localized("Guardar")) {
          save(design)
          dismiss()
        }.keyboardShortcut(.defaultAction).disabled(model == nil || duplicate || !design.valid)
      }
    }.padding(24).frame(width: 540)
  }
}
