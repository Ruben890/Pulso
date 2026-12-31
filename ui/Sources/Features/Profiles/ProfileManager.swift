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
          Text(localized(ProfilesMessage.profilesForText) + hub.pad.title).font(.title2.bold())
            .lineLimit(2)
            .fixedSize(horizontal: false, vertical: true).help(hub.pad.title)
          Text(localized(ProfilesMessage.savedOnThisMac)).foregroundStyle(.secondary)
        }
        Spacer()
        Button {
          dismiss()
        } label: {
          Text(localized(ProfilesMessage.done)).frame(minWidth: 64)
        }.fixedSize().keyboardShortcut(.cancelAction)
      }
      if !hub.invalid {
        if !hub.canEdit {
          Text(localized(ProfilesMessage.localProfileHint))
            .foregroundStyle(.orange)
        }
        if hub.canEdit {
          Text(
            localized(
              ProfilesMessage.createAProfileFromTheCurrentSettings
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
            hub.settings.motorPower == 0
              ? localized(ProfilesMessage.disabledFeminine)
              : DisplayFormat.percent(hub.settings.motorPower)
          ).foregroundStyle(.secondary)
        }
        HStack {
          TextField(localized(ProfilesMessage.profileName), text: $name).textFieldStyle(
            .roundedBorder)
          Button(localized(ProfilesMessage.createProfile), action: { creating = true }).buttonStyle(
            .borderedProminent
          )
          .disabled(
            !hub.profiles.canAdd(name))
        }.controlSize(.large)
        if !name.isEmpty && !hub.profiles.canAdd(name) {
          Text(localized(ProfilesMessage.profileNameRequirements)).foregroundStyle(.orange)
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
                        Text(localized(CommonMessage.primary)).font(.caption).foregroundStyle(
                          .secondary)
                      }
                    }
                    Spacer()
                    if hub.profiles.activeName == entry {
                      Label(
                        localized(ProfilesMessage.active),
                        systemImage: SystemSymbol.checkmarkCircleFill.rawValue
                      )
                      .foregroundStyle(.green).fixedSize()
                    } else {
                      Text(localized(ProfilesMessage.use)).foregroundStyle(Color.accentColor)
                        .fixedSize()
                    }
                  }.contentShape(Rectangle())
                }.buttonStyle(.plain).disabled(hub.saving)
                DeleteProfileButton(name: entry)
              }.padding(10).background(
                .quaternary.opacity(0.45), in: RoundedRectangle(cornerRadius: 10))
            }
          }
        }.frame(height: 140)
        Text(localized(ProfilesMessage.editableProfileHint)).font(
          .caption
        )
        .foregroundStyle(.secondary)
      } else {
        Text(
          localized(ProfilesMessage.cannotReadTheSavedProfile)
        )
      }
      Notice()
    }.padding(24).frame(width: 530)
      .alert(localized(ProfilesMessage.saveThisDraftAsAProfileQuestion), isPresented: $creating) {
        Button(localized(ProfilesMessage.createProfile), action: create)
        Button(localized(CommonMessage.cancel), role: .cancel) {}
      } message: {
        Text(name + localized(ProfilesMessage.willBeSavedAndActivatedOnThis))
      }
  }
}
