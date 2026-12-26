import SwiftUI

struct AddController: View {
  let existing: [SavedController]
  let save: (ControllerDesign) -> Void
  @Environment(\.dismiss) private var dismiss
  @State private var editedName: String?
  @State private var usbNames: [String: String] = [:]

  @State private var bluetooth = false
  private var usbDevices: [Pad] { hub.available.filter { !$0.isBluetooth } }

  private var suggestedName: String {
    if usbDevices.count == 1, let device = usbDevices.first {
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
      HStack {
        Text(localized("Añadir mando")).font(.title.bold())
        Spacer()
        Button("Bluetooth") { bluetooth = true }
      }
      Text(localized("Detectados por USB")).font(.headline)
      if usbDevices.isEmpty {
        Text(localized("No hay mandos nuevos conectados.")).foregroundStyle(.secondary)
      } else {
        ScrollView {
          VStack(alignment: .leading, spacing: 14) {
            ForEach(usbDevices) { device in
              VStack(alignment: .leading, spacing: 6) {
                Label(device.brand ?? localized("Mando USB"), systemImage: "gamecontroller").font(
                  .headline)
                HStack(spacing: 12) {
                  TextField(localized("Nombre"), text: usbName(device))
                    .textFieldStyle(.roundedBorder)
                    .accessibilityLabel(localized("Nombre") + " · " + device.title)
                  Button {
                    hub.register(device, name: usbName(device).wrappedValue)
                  } label: {
                    Text(localized("Añadir")).frame(minWidth: 64)
                  }.buttonStyle(.borderedProminent)
                }
              }
            }
          }.padding(.vertical, 4)
        }.scrollClipDisabled().frame(height: min(204, CGFloat(usbDevices.count) * 68))
      }
      Notice()
      Divider()
      Text(localized("Diseño sin conexión")).font(.headline)
      Grid(alignment: .leading, horizontalSpacing: 14, verticalSpacing: 12) {
        GridRow {
          Text(localized("Modelo"))
          Picker(localized("Modelo"), selection: $model) {
            Text(localized("Elige un modelo")).tag(nil as Glyph?)
            ForEach(Glyph.allCases, id: \.self) { Text($0.label).tag(Optional($0)) }
          }.labelsHidden().frame(maxWidth: .infinity, alignment: .leading)
        }
        GridRow {
          Text(localized("Nombre"))
          TextField(
            "", text: Binding(get: { editedName ?? suggestedName }, set: { editedName = $0 })
          )
          .textFieldStyle(.roundedBorder).accessibilityLabel(localized("Nombre"))
        }
      }
      if model != nil && (duplicate || !design.valid) {
        Text(localized("Usa un nombre único de hasta 100 caracteres.")).foregroundStyle(.secondary)
      }
      Divider()
      HStack {
        Spacer()
        Button {
          dismiss()
        } label: {
          Text(localized("Cancelar")).frame(minWidth: 64)
        }.keyboardShortcut(.cancelAction)
        Button {
          save(design)
          dismiss()
        } label: {
          Text(localized("Guardar")).frame(minWidth: 64)
        }.keyboardShortcut(.defaultAction).disabled(model == nil || duplicate || !design.valid)
      }
    }.padding(24).frame(width: 540)
      .sheet(isPresented: $bluetooth) { BluetoothPanel() }
  }
}
