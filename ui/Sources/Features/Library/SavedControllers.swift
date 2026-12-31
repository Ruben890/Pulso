import SwiftUI

struct SavedControllers: View {
  @AppStorage(PreferenceKey.savedControllers) private var data = Data()
  @EnvironmentObject private var hub: Hub
  @State private var selected: SavedController?
  @State private var renaming: SavedController?
  @State private var removing: SavedController?

  private var items: [SavedController] {
    (try? PreferenceData.decode([SavedController].self, from: data)) ?? []
  }

  private func store(_ list: [SavedController]) {
    if let encoded = try? PreferenceData.encode(list) { data = encoded }
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      if !items.isEmpty {
        Text(localized(LibraryMessage.saved)).font(.caption.bold()).foregroundStyle(.secondary)
      }
      ForEach(items) { item in
        HStack {
          Button {
            selected = item
          } label: {
            Label(item.design.name, systemImage: SystemSymbol.paintpalette.rawValue).lineLimit(2)
          }
          Spacer()
          Button {
            renaming = item
          } label: {
            Image(systemName: SystemSymbol.pencil.rawValue)
          }.accessibilityLabel(localized(LibraryMessage.rename))
          Button {
            removing = item
          } label: {
            Image(systemName: SystemSymbol.trash.rawValue)
          }.accessibilityLabel(localized(CommonMessage.delete))
        }
      }
    }.padding(.top, 10).frame(maxWidth: .infinity, alignment: .leading)
      .sheet(isPresented: $hub.addingController) {
        AddController(existing: items) { design in
          store(items + [SavedController(id: Int.random(in: 1...Int.max), design: design)])
        }
      }
      .sheet(item: $renaming) { item in
        RenameController(
          device: item.pad, reserved: items.filter { $0.id != item.id }.map { $0.design.name }
        ) { name in
          guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
          let design = ControllerDesign(version: 1, name: name, model: item.design.model)
          guard design.valid else { return }
          var list = items
          list[index] = SavedController(id: item.id, design: design)
          store(list)
        }
      }
      .sheet(item: $selected) { item in
        VStack {
          Customize(pad: item.pad)
          Button(localized(CommonMessage.close)) { selected = nil }.keyboardShortcut(.cancelAction)
            .padding(
              .bottom)
        }.frame(width: 900, height: 630)
      }
      .alert(item: $removing) { item in
        Alert(
          title: Text(localized(LibraryMessage.deleteSavedDesignQuestion)),
          message: Text(item.design.name),
          primaryButton: .destructive(Text(localized(CommonMessage.delete))) {
            store(items.filter { $0.id != item.id })
          }, secondaryButton: .cancel(Text(localized(CommonMessage.cancel))))
      }
  }
}
