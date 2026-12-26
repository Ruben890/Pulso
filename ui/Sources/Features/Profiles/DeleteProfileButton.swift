import SwiftUI

struct DeleteProfileButton: View {
  @EnvironmentObject private var hub: Hub
  let name: String?
  @State private var pending: Request?

  private struct Request {
    let device: Pad
    let name: String
    let settings: Settings
  }

  private func request(_ entry: String) {
    guard hub.profiles.canRemove(entry), let settings = hub.profiles.entries[entry] else { return }
    pending = Request(device: hub.pad, name: entry, settings: settings)
  }

  private func confirm(_ entry: Request) {
    guard hub.active, hub.pad == entry.device, hub.profiles.canRemove(entry.name),
      hub.profiles.entries[entry.name] == entry.settings
    else {
      hub.error = localized("El mando o el perfil cambió. Vuelve a intentarlo.")
      return
    }
    var book = hub.profiles
    book.remove(entry.name)
    guard let active = book.activeName, let value = book.entries[active] else { return }
    hub.save(value, profiles: book)
  }

  private var icon: some View {
    Image(systemName: "trash").foregroundStyle(.red)
  }

  var body: some View {
    Group {
      if let name, !hub.profiles.canRemove(name) {
        Image(systemName: "lock.fill").foregroundStyle(.secondary)
          .accessibilityLabel(localized("Perfil protegido"))
          .help(localized("Perfil protegido"))
      } else if let name {
        Button {
          request(name)
        } label: {
          icon
        }
        .accessibilityLabel(localized("Eliminar perfil ") + name)
        .help(localized("Eliminar perfil ") + name)
      } else {
        Menu {
          ForEach(hub.profiles.names.filter(hub.profiles.canRemove), id: \.self) { entry in
            Button(entry) { request(entry) }
          }
        } label: {
          icon
        }
        .menuIndicator(.hidden)
        .fixedSize()
        .accessibilityLabel(localized("Eliminar perfil"))
        .help(
          localized(hub.profiles.names.isEmpty ? "No hay perfiles guardados" : "Eliminar perfil"))
      }
    }
    .disabled(hub.invalid || hub.saving || hub.profiles.names.isEmpty)
    .alert(
      localized("¿Eliminar el perfil?"),
      isPresented: Binding(get: { pending != nil }, set: { if !$0 { pending = nil } }),
      presenting: pending
    ) { entry in
      Button(localized("Cancelar"), role: .cancel) {}
      Button("OK", role: .destructive) { confirm(entry) }
    } message: { entry in
      Text(
        "«" + entry.name + "»"
          + localized(
            " se eliminará de este Mac. Si está activo, se volverá al perfil principal."
          ))
    }
  }
}
