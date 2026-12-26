import SwiftUI

struct SavedControllers: View {
  @AppStorage("savedControllers.v1") private var data = Data()
  @EnvironmentObject private var hub: Hub
  @State private var selected: SavedController?
  @State private var renaming: SavedController?
  @State private var removing: SavedController?

  private var items: [SavedController] {
    (try? JSONDecoder().decode([SavedController].self, from: data)) ?? []
  }

  private func store(_ list: [SavedController]) {
    if let encoded = try? JSONEncoder().encode(list) { data = encoded }
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      Button {
        hub.addingController = true
      } label: {
        Label(localized("Añadir mando"), systemImage: "plus.circle")
      }
      if !items.isEmpty {
        Text(localized("GUARDADOS")).font(.caption.bold()).foregroundStyle(.secondary)
      }
      ForEach(items) { item in
        HStack {
          Button {
            selected = item
          } label: {
            Label(item.design.name, systemImage: "paintpalette").lineLimit(2)
          }
          Spacer()
          Button {
            renaming = item
          } label: {
            Image(systemName: "pencil")
          }.accessibilityLabel(localized("Cambiar nombre"))
          Button {
            removing = item
          } label: {
            Image(systemName: "trash")
          }.accessibilityLabel(localized("Eliminar"))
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
          Button(localized("Cerrar")) { selected = nil }.keyboardShortcut(.cancelAction).padding(
            .bottom)
        }.frame(width: 900, height: 630)
      }
      .alert(item: $removing) { item in
        Alert(
          title: Text(localized("¿Eliminar el diseño guardado?")), message: Text(item.design.name),
          primaryButton: .destructive(Text(localized("Eliminar"))) {
            store(items.filter { $0.id != item.id })
          }, secondaryButton: .cancel(Text(localized("Cancelar"))))
      }
  }
}
