import SwiftUI

struct Library: View {
  @EnvironmentObject var hub: Hub
  @AppStorage(PreferenceKey.language) private var language = AppLanguage.system
  @State private var forgetting: Pad?
  @State private var deleting: Pad?
  @State private var preferences = false
  var body: some View {
    HStack(spacing: 0) {
      VStack(alignment: .leading, spacing: 15) {
        Text(AppIdentity.name).font(.title.bold())
        Button {
          preferences = false
        } label: {
          Label(localized(LibraryMessage.home), systemImage: SystemSymbol.house.rawValue).font(
            .headline)
        }
        Text(
          localized(
            CommonMessage.controllers, hub.pads.count + hub.remembered.count + hub.available.count)
        )
        .font(.caption.bold()).foregroundStyle(
          .secondary)
        ScrollView {
          ForEach(Array(hub.pads.enumerated()), id: \.element.id) { index, device in
            Button {
              preferences = false
              hub.select(device.id)
            } label: {
              Label(device.title, systemImage: SystemSymbol.numberedCircle(index + 1)).lineLimit(2)
                .frame(
                  maxWidth: .infinity, alignment: .leading
                ).padding(10)
                .foregroundStyle(!preferences && device.id == hub.pad.id ? Color.white : .primary)
                .background(
                  !preferences && device.id == hub.pad.id ? Color.blue : .clear,
                  in: RoundedRectangle(cornerRadius: 9))
            }.buttonStyle(.plain).disabled(hub.saving)
              .contextMenu {
                if !device.isBluetooth {
                  Button(localized(LibraryMessage.removeFromMyControllers)) { forgetting = device }
                } else {
                  Button(localized(CommonMessage.bluetoothSettings)) { RadioModel.openSettings() }
                }
                Button(localized(LibraryMessage.deleteController), role: .destructive) {
                  deleting = device
                }
              }
          }
          ForEach(hub.available + hub.remembered) { device in
            Button {
              preferences = false
              if device.isOffline { RadioModel.openSettings() } else { hub.addingController = true }
            } label: {
              Label(
                hub.listTitle(device),
                systemImage: device.isOffline
                  ? SystemSymbol.circleDashed.rawValue : SystemSymbol.gamecontroller.rawValue
              )
              .lineLimit(2).frame(maxWidth: .infinity, alignment: .leading).padding(10)
              .foregroundStyle(device.isOffline ? Color.secondary : .primary)
            }.buttonStyle(.plain).help(
              device.isOffline
                ? localized(CommonMessage.disconnected) : localized(CommonMessage.addController))
          }
          SavedControllers()
        }
        Text(AppIdentity.name + " " + AppIdentity.versionDescription).font(.callout)
          .foregroundStyle(.secondary)
        Divider()
        Button {
          preferences = true
        } label: {
          Label(localized(LibraryMessage.settings), systemImage: SystemSymbol.gearshape.rawValue)
        }
      }.buttonStyle(.plain).padding(20).frame(width: 205).background(.regularMaterial)
      Divider()
      VStack {
        if preferences {
          Preferences().id(language)
        } else {
          ScrollView {
            VStack(alignment: .leading, spacing: 20) {
              HStack {
                Text(localized(LibraryMessage.home)).font(.largeTitle.bold())
                Spacer()
                Text(
                  hub.virtualActive
                    ? localized(LibraryMessage.virtualControllerActive)
                    : localized(LibraryMessage.virtualControllerInactive)
                )
                .foregroundStyle(.secondary)
                HelpIcon(.hid)
              }
              HomeControllers()
              if hub.active {
                SelectedController { deleting = $0 }.id(hub.pad.id + language.rawValue)
              }
              if !hub.virtualActive {
                Divider()
                AppList(apps: hub.apps)
              }
            }.padding(24).frame(maxWidth: 840)
          }
        }
        if !hub.connectionNotice.isEmpty {
          Label(hub.connectionNotice, systemImage: SystemSymbol.checkmarkCircleFill.rawValue)
            .padding(6)
            .foregroundStyle(.green)
        }
        Notice()
      }.frame(maxWidth: .infinity, maxHeight: .infinity)
    }.onReceive(
      NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)
    ) { _ in Task { await hub.refresh() } }
    .onChange(of: hub.profileRequest) { if hub.profileRequest != nil { preferences = false } }
    .onChange(of: hub.addingController) { if hub.addingController { preferences = false } }
    .alert(item: $forgetting) { device in
      Alert(
        title: Text(localized(LibraryMessage.removeControllerFromHomeQuestion)),
        message: Text(
          device.title + "\n" + localized(LibraryMessage.yourProfilesAndCalibrationWillBePreserved)),
        primaryButton: .destructive(Text(DisplayFormat.confirmation)) {
          if hub.pads.contains(device) { hub.forget(device) }
        },
        secondaryButton: .cancel(Text(localized(CommonMessage.cancel))))
    }
    .alert(
      localized(LibraryMessage.deleteThisControllerAndAllItsProfilesQuestion),
      isPresented: Binding(
        get: { deleting != nil }, set: { if !$0 { deleting = nil } }
      ), presenting: deleting
    ) { device in
      Button(localized(CommonMessage.cancel), role: .cancel) {}
      Button(localized(LibraryMessage.deleteController), role: .destructive) {
        hub.deleteController(device)
      }
    } message: { device in
      Text(
        device.title + "\n"
          + localized(
            LibraryMessage.allProfilesIncludingThePrimaryOneCalibration
          ))
    }
    .frame(minWidth: 780, minHeight: 540)
  }
}
