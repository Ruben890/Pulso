import SwiftUI

struct Panel: View {
  @EnvironmentObject var hub: Hub

  let open: (Screen) -> Void

  var body: some View {
    VStack(spacing: 12) {
      HStack(spacing: 12) {
        Text(AppIdentity.name).font(.headline)
        if hub.pads.count > 1 {
          Text(localized(CommonMessage.controllers, hub.pads.count)).font(.caption.weight(.medium))
            .foregroundStyle(.secondary)
        }
        Spacer(minLength: 8)
        Button {
          hub.addingController = true
          open(.library)
        } label: {
          Label(localized(CommonMessage.addController), systemImage: SystemSymbol.plus.rawValue)
        }.buttonStyle(.plain)

        Button {
          hub.lab.stop()
          hub.stop()
          NSApp.terminate(nil)
        } label: {
          Image(systemName: SystemSymbol.power.rawValue).frame(width: 22, height: 22).contentShape(
            Rectangle())
        }.buttonStyle(.plain).help(localized(MenuBarMessage.quitPulso))
      }
      if hub.active {
        if hub.pads.count > 1 {
          ControllerGrid()
        } else {
          Art(hub.pad).id(hub.pad.id).frame(height: 98)
          Text(hub.pad.title).font(.title2.bold()).lineLimit(2).multilineTextAlignment(.center)
            .help(hub.pad.title)
          HStack(spacing: 6) {
            Circle().fill(.green).frame(width: 8, height: 8)
            Text(hub.status).foregroundStyle(.secondary)
            if !hub.pad.isOffline {
              MenuBattery(pad: hub.pad)
            }
          }
        }
        HStack {
          Button {
            hub.showLab()
          } label: {
            Label(localized(CommonMessage.test), systemImage: SystemSymbol.waveformPathEcg.rawValue)
              .frame(
                maxWidth: .infinity)
          }
          Route(
            screen: .editor, title: localized(CommonMessage.configure),
            glyph: .sliderHorizontal3,
            open: open
          )
          .buttonStyle(
            .borderedProminent)
        }.controlSize(.large).disabled(hub.pad.isOffline)
      } else {
        Label(
          localized(MenuBarMessage.noControllerConnected),
          systemImage: SystemSymbol.gamecontroller.rawValue
        )
        .foregroundStyle(
          .secondary)
      }
      Divider()
      Route(
        screen: .library, title: localized(MenuBarMessage.openPulso), glyph: .macwindow, open: open
      )
      .buttonStyle(
        .plain)
    }.padding(16).frame(width: 384).fixedSize(horizontal: false, vertical: true)
  }
}
