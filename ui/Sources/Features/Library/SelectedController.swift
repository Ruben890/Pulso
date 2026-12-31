import SwiftUI

struct SelectedController: View {
  @EnvironmentObject var hub: Hub

  let onDelete: (Pad) -> Void

  @State private var renaming = false
  @State private var showProfiles = false

  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      HStack(spacing: 18) {
        Art(hub.pad).frame(width: 178, height: 128)
        VStack(alignment: .leading, spacing: 7) {
          if let brand = hub.pad.brand { Text(brand).font(.headline).foregroundStyle(.secondary) }
          HStack {
            Text(hub.pad.title).font(.title2.bold()).lineLimit(2).help(hub.pad.title)
            Button {
              renaming = true
            } label: {
              Image(systemName: SystemSymbol.pencil.rawValue)
            }.buttonStyle(.borderless).help(localized(LibraryMessage.rename)).accessibilityLabel(
              localized(LibraryMessage.rename))
          }.sheet(isPresented: $renaming) {
            RenameController(
              device: hub.pad,
              reserved: hub.profiles.names.filter { $0 != hub.profiles.primaryName }
            ) { hub.rename(hub.pad, name: $0) }
          }
          HStack {
            Circle().fill(.green).frame(width: 8, height: 8)
            Text(hub.status)
            if !hub.pad.isOffline {
              Text("·").foregroundStyle(.secondary)
              ControllerBattery(pad: hub.pad)
            }
          }
          HStack(spacing: 4) {
            Text(hub.profileStatus).lineLimit(1).truncationMode(.middle).help(hub.profileStatus)
            HelpIcon(.profile)
          }
          if hub.pad.isBluetooth { DisconnectButton(pad: hub.pad).controlSize(.small) }
          if hub.canEdit {
            HStack(spacing: 4) {
              Text(
                hub.calibrated
                  ? localized(CommonMessage.calibrationSaved)
                  : localized(LibraryMessage.calibrationPending))
              HelpIcon(.calibration)
            }
          }
        }.foregroundStyle(.primary)
      }
      HStack {
        Route(
          screen: .editor,
          title: hub.canEdit
            ? localized(CommonMessage.configure) : localized(LibraryMessage.viewButtons),
          glyph: .sliderHorizontal3
        ).buttonStyle(.borderedProminent)
        Button {
          hub.showLab()
        } label: {
          Label(localized(CommonMessage.test), systemImage: SystemSymbol.waveformPathEcg.rawValue)
            .frame(
              maxWidth: .infinity)
        }
        Button {
          hub.showGyroscope()
        } label: {
          Label(localized(CommonMessage.gyroscope), systemImage: SystemSymbol.move3d.rawValue)
            .frame(
              maxWidth: .infinity)
        }
        Route(
          screen: .appearance, title: localized(LibraryMessage.customize), glyph: .paintpalette)
      }.controlSize(.large)
      HStack {
        TestSummary(pad: hub.pad)
        Spacer()
        Button {
          showProfiles = true
        } label: {
          Label(
            hub.pad.hasDraft
              ? localized(LibraryMessage.setUpDraft) : localized(LibraryMessage.profiles),
            systemImage: SystemSymbol.squareStack.rawValue
          )
        }
        .onChange(of: hub.profileRequest, initial: true) {
          if hub.profileRequest == hub.pad.id {
            showProfiles = true
            hub.profileRequest = nil
          }
        }
        .sheet(isPresented: $showProfiles) { ProfileManager().environmentObject(hub) }
        Button(role: .destructive) {
          onDelete(hub.pad)
        } label: {
          Label(
            localized(LibraryMessage.deleteController), systemImage: SystemSymbol.trash.rawValue)
        }.disabled(hub.saving)

      }
    }.padding(16).background(.quaternary.opacity(0.45), in: RoundedRectangle(cornerRadius: 16))
  }
}

private struct TestSummary: View {
  @AppStorage private var legacy: String
  @AppStorage private var record: Data
  @State private var expanded = false

  init(pad: Pad) {
    _legacy = AppStorage(wrappedValue: localized(LibraryMessage.notTested), pad.labKey)
    _record = AppStorage(wrappedValue: Data(), LabHistory.key(pad.labKey))
  }

  var body: some View {
    let status = LabHistory.display(record, legacy: legacy)
    DisclosureGroup(isExpanded: $expanded) {
      Text(status).frame(maxWidth: .infinity, alignment: .leading).fixedSize(
        horizontal: false, vertical: true)
    } label: {
      Text(localized(LibraryMessage.lastTestPrefixText) + LabHistory.summary(status))
    }.font(.callout).foregroundStyle(.secondary)
  }
}
