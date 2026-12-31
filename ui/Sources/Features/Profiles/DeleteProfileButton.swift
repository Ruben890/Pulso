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
      hub.error = localized(ProfilesMessage.theControllerOrProfileChangedTryAgain)
      return
    }
    var book = hub.profiles
    book.remove(entry.name)
    guard let active = book.activeName, let value = book.entries[active] else { return }
    hub.save(value, profiles: book)
  }

  private var icon: some View {
    Image(systemName: SystemSymbol.trash.rawValue).foregroundStyle(.red)
  }

  var body: some View {
    Group {
      if let name, !hub.profiles.canRemove(name) {
        Image(systemName: SystemSymbol.lockFill.rawValue).foregroundStyle(.secondary)
          .accessibilityLabel(localized(ProfilesMessage.protectedProfile))
          .help(localized(ProfilesMessage.protectedProfile))
      } else if let name {
        Button {
          request(name)
        } label: {
          icon
        }
        .accessibilityLabel(localized(ProfilesMessage.deleteProfileText) + name)
        .help(localized(ProfilesMessage.deleteProfileText) + name)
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
        .accessibilityLabel(localized(ProfilesMessage.deleteProfile))
        .help(
          localized(
            hub.profiles.names.isEmpty
              ? ProfilesMessage.noSavedProfiles.rawValue : ProfilesMessage.deleteProfile.rawValue))
      }
    }
    .disabled(hub.invalid || hub.saving || hub.profiles.names.isEmpty)
    .alert(
      localized(ProfilesMessage.deleteProfileQuestion),
      isPresented: Binding(get: { pending != nil }, set: { if !$0 { pending = nil } }),
      presenting: pending
    ) { entry in
      Button(localized(CommonMessage.cancel), role: .cancel) {}
      Button(DisplayFormat.confirmation, role: .destructive) { confirm(entry) }
    } message: { entry in
      Text(
        "«" + entry.name + "»"
          + localized(
            ProfilesMessage.deleteProfileConsequences
          ))
    }
  }
}
