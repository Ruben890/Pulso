import SwiftUI

struct SavedControllers: View {
  @AppStorage("savedControllers.v1") private var data = Data()
  @State private var adding = false
  @State private var selected: SavedController?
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
        adding = true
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
            removing = item
          } label: {
            Image(systemName: "trash")
          }.accessibilityLabel(localized("Eliminar"))
        }
      }
    }.padding(.top, 10).frame(maxWidth: .infinity, alignment: .leading)
      .sheet(isPresented: $adding) {
        AddController(existing: items) { design in
          store(items + [SavedController(id: Int.random(in: 1...Int.max), design: design)])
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
