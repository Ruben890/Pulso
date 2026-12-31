import SwiftUI

struct AddController: View {
  let existing: [SavedController]
  let save: (ControllerDesign) -> Void
  @Environment(\.dismiss) private var dismiss
  @State private var editedName: String?
  @State private var deviceNames: [String: String] = [:]

  @State private var bluetooth = false
  private var connectedDevices: [Pad] { hub.available }

  private var suggestedName: String {
    if connectedDevices.count == 1, let device = connectedDevices.first {
      return deviceNames[device.id] ?? device.title
    }
    return model?.label ?? ""
  }

  private func deviceName(_ device: Pad) -> Binding<String> {
    Binding(get: { deviceNames[device.id] ?? device.title }, set: { deviceNames[device.id] = $0 })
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
        Text(localized(CommonMessage.addController)).font(.title.bold())
        Spacer()
        Button(localized(LibraryMessage.findViaBluetooth)) { bluetooth = true }
      }
      Text(localized(LibraryMessage.connectedControllers)).font(.headline)
      if connectedDevices.isEmpty {
        Text(localized(LibraryMessage.noNewControllersConnected)).foregroundStyle(.secondary)
      } else {
        ScrollView {
          VStack(alignment: .leading, spacing: 14) {
            ForEach(connectedDevices) { device in
              VStack(alignment: .leading, spacing: 6) {
                Label(
                  device.isBluetooth ? DisplayFormat.bluetooth : DisplayFormat.usb,
                  systemImage: SystemSymbol.gamecontroller.rawValue
                ).font(
                  .headline)
                HStack(spacing: 12) {
                  TextField(localized(CommonMessage.name), text: deviceName(device))
                    .textFieldStyle(.roundedBorder)
                    .accessibilityLabel(localized(CommonMessage.name) + " · " + device.title)
                  Button {
                    hub.register(device, name: deviceName(device).wrappedValue)
                  } label: {
                    Text(localized(CommonMessage.add)).frame(minWidth: 64)
                  }.buttonStyle(.borderedProminent)
                }
              }
            }
          }.padding(.vertical, 4)
        }.scrollClipDisabled().frame(height: min(204, CGFloat(connectedDevices.count) * 68))
      }
      Notice()
      Divider()
      Text(localized(LibraryMessage.offlineDesign)).font(.headline)
      Grid(alignment: .leading, horizontalSpacing: 14, verticalSpacing: 12) {
        GridRow {
          Text(localized(CommonMessage.model))
          Picker(localized(CommonMessage.model), selection: $model) {
            Text(localized(LibraryMessage.chooseAModel)).tag(nil as Glyph?)
            ForEach(Glyph.allCases, id: \.self) { Text($0.label).tag(Optional($0)) }
          }.labelsHidden().frame(maxWidth: .infinity, alignment: .leading)
        }
        GridRow {
          Text(localized(CommonMessage.name))
          TextField(
            "", text: Binding(get: { editedName ?? suggestedName }, set: { editedName = $0 })
          )
          .textFieldStyle(.roundedBorder).accessibilityLabel(localized(CommonMessage.name))
        }
      }
      if model != nil && (duplicate || !design.valid) {
        Text(localized(LibraryMessage.useAUniqueNameUpTo100)).foregroundStyle(.secondary)
      }
      Divider()
      HStack {
        Spacer()
        Button {
          dismiss()
        } label: {
          Text(localized(CommonMessage.cancel)).frame(minWidth: 64)
        }.keyboardShortcut(.cancelAction)
        Button {
          save(design)
          dismiss()
        } label: {
          Text(localized(CommonMessage.save)).frame(minWidth: 64)
        }.keyboardShortcut(.defaultAction).disabled(model == nil || duplicate || !design.valid)
      }
    }.padding(24).frame(width: 540)
      .sheet(isPresented: $bluetooth) { BluetoothPanel() }
  }
}
