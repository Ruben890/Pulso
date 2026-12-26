import SwiftUI

struct ProfileManager: View {
  @EnvironmentObject private var hub: Hub
  @Environment(\.dismiss) private var dismiss
  @State private var name = ""
  @State private var creating = false

  private func create() {
    var book = hub.profiles
    book.add(name, settings: hub.settings)
    hub.save(hub.settings, profiles: book)
    if hub.profiles == book { name = "" }
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      HStack {
        Art(hub.pad, compact: true).frame(width: 88, height: 62)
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
          Text(localized("Perfil local. Las opciones disponibles dependen del mando."))
            .foregroundStyle(.orange)
        }
        if hub.canEdit {
          Text(
            localized(
              "Crea un perfil con los ajustes actuales. Los cambios que guardes en Configurar se aplicarán al perfil activo."
            )
          ).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }
        if hub.pad.supportsLink { TransportLinkMenu(pad: hub.pad) }
        ProfileCharge(device: hub.pad, profile: hub.profiles.activeName)
          .id(ChargeReminder.key(hub.pad, profile: hub.profiles.activeName))
        HStack {
          ProfileVibration()
          ProfileRecoveryMenu(pad: hub.pad).id(hub.pad.registrationKey)
          Spacer()
          Text(
            hub.settings.motorPower == 0 ? localized("Desactivada") : "\(hub.settings.motorPower)%"
          ).foregroundStyle(.secondary)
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
                Button {
                  if hub.profiles.activeName != entry { hub.activateProfile(entry) }

                } label: {
                  HStack {
                    VStack(alignment: .leading, spacing: 3) {
                      Text(entry).lineLimit(2).multilineTextAlignment(.leading).help(entry)
                      if entry == hub.profiles.primaryName {
                        Text(localized("Principal")).font(.caption).foregroundStyle(.secondary)
                      }
                    }
                    Spacer()
                    if hub.profiles.activeName == entry {
                      Label(localized("Activo"), systemImage: "checkmark.circle.fill")
                        .foregroundStyle(.green).fixedSize()
                    } else {
                      Text(localized("Usar")).foregroundStyle(Color.accentColor).fixedSize()
                    }
                  }.contentShape(Rectangle())
                }.buttonStyle(.plain).disabled(hub.saving)
                DeleteProfileButton(name: entry)
              }.padding(10).background(
                .quaternary.opacity(0.45), in: RoundedRectangle(cornerRadius: 10))
            }
          }
        }.frame(height: 140)
        Text(localized("El perfil principal se puede editar, pero siempre se conserva.")).font(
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
  }
}
