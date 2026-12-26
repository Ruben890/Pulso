import SwiftUI

struct ProfileManager: View {
  @EnvironmentObject private var hub: Hub
  @Environment(\.dismiss) private var dismiss
  @State private var name = ""
  @State private var creating = false
  @State private var removing: String?

  private func create() {
    var book = hub.profiles
    book.add(name, settings: hub.settings)
    hub.save(hub.settings, profiles: book)
    if hub.profiles == book { name = "" }
  }

  private func apply(_ name: String) {
    var book = hub.profiles
    book.activeName = name
    guard let value = book.entries[name] else { return }
    hub.save(value, profiles: book)
  }

  private func remove(_ name: String) {
    var book = hub.profiles
    book.remove(name)
    hub.save(hub.settings, profiles: book)
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      HStack {
        Art(hub.pad).frame(width: 88, height: 62)
        VStack(alignment: .leading) {
          Text(localized("Perfiles de ") + hub.pad.title).font(.title2.bold()).lineLimit(2)
            .fixedSize(horizontal: false, vertical: true).help(hub.pad.title)
          Text(localized("Guardados en este Mac")).foregroundStyle(.secondary)
        }
        Spacer()
        Button {
          dismiss()
        } label: {
          Text(localized("Listo")).frame(minWidth: 64)
        }.fixedSize().keyboardShortcut(.cancelAction)
      }
      if !hub.invalid {
        if !hub.canEdit {
          Text(localized("Perfil local. Este modelo solo admite personalización visual en Pulso."))
            .foregroundStyle(.orange)
        }
        if hub.canEdit {
          Text(
            localized(
              "Crea un perfil con los ajustes actuales. Los cambios que guardes en Configurar se aplicarán al perfil activo."
            )
          ).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }
        HStack {
          TextField(localized("Nombre del perfil"), text: $name).textFieldStyle(.roundedBorder)
          Button(localized("Crear perfil"), action: { creating = true }).buttonStyle(
            .borderedProminent
          )
          .disabled(
            !hub.profiles.canAdd(name))
        }.controlSize(.large)
        if !name.isEmpty && !hub.profiles.canAdd(name) {
          Text(localized("Usa un nombre único de 1 a 40 caracteres.")).foregroundStyle(.orange)
        }
        Divider()
        ScrollView {
          VStack(spacing: 10) {
            ForEach(hub.profiles.names, id: \.self) { entry in
              HStack {
                Label(entry, systemImage: "gamecontroller").lineLimit(1)
                Spacer()
                if hub.profiles.activeName == entry {
                  Label(localized("Activo"), systemImage: "checkmark.circle.fill").foregroundStyle(
                    .green)
                } else {
                  Button(localized("Usar")) { apply(entry) }
                }
                Button {
                  removing = entry
                } label: {
                  Image(systemName: "trash")
                }.help(localized("Eliminar perfil ") + entry)
              }.padding(10).background(
                .quaternary.opacity(0.45), in: RoundedRectangle(cornerRadius: 10))
            }
          }
        }.frame(height: 140)
        Text(localized("Eliminar un perfil conserva los ajustes que ya usa el mando.")).font(
          .caption
        )
        .foregroundStyle(.secondary)
      } else {
        Text(
          localized("No se pudo leer el perfil guardado.")
        )
      }
      Notice()
    }.padding(24).frame(width: 530)
      .alert(localized("¿Guardar el borrador como perfil?"), isPresented: $creating) {
        Button(localized("Crear perfil"), action: create)
        Button(localized("Cancelar"), role: .cancel) {}
      } message: {
        Text(name + localized(" se guardará en este Mac y quedará activo."))
      }
      .alert(
        localized("¿Eliminar el perfil?"),
        isPresented: Binding(get: { removing != nil }, set: { if !$0 { removing = nil } }),
        presenting: removing
      ) { entry in
        Button(localized("Eliminar"), role: .destructive) { remove(entry) }
        Button(localized("Cancelar"), role: .cancel) {}
      } message: { entry in
        Text(entry + localized(" se eliminará de este Mac. Los demás perfiles se conservan."))
      }
  }
}
