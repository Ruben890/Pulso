import SwiftUI

enum LabScreen {
  case controls, gyroscope, dsu

  var title: String {
    switch self {
    case .controls: localized("Pulso · Laboratorio")
    case .gyroscope: "Pulso · " + localized("Giroscopio")
    case .dsu: "Pulso · DSU"
    }
  }
}

@MainActor final class LabWindow: NSObject, NSWindowDelegate {
  let session = LabSession()
  private var windows = [LabScreen: NSWindow]()
  var isOpen: Bool { windows[.controls] != nil || windows[.gyroscope] != nil }

  func show(_ hub: Hub, screen: LabScreen) {
    if windows[screen] == nil {
      let view = LabContainer(screen: screen).environmentObject(hub)
      let panel = NSWindow(contentViewController: NSHostingController(rootView: view))
      panel.isReleasedWhenClosed = false
      panel.title = screen.title
      panel.delegate = self
      panel.center()
      windows[screen] = panel
    }
    NSApp.activate(ignoringOtherApps: true)
    windows[screen]?.makeKeyAndOrderFront(nil)
    updateVisibility()
  }

  private func updateVisibility() {
    session.setVisible(
      !isOpen
        || windows.contains { screen, panel in
          screen != .dsu && (panel.occlusionState.contains(.visible) || panel.attachedSheet != nil)
        })
  }

  func windowDidChangeOcclusionState(_ notification: Notification) {
    updateVisibility()
  }

  func windowWillClose(_ notification: Notification) {
    guard let panel = notification.object as? NSWindow,
      let screen = windows.first(where: { $0.value === panel })?.key
    else { return }
    windows.removeValue(forKey: screen)
    if screen != .dsu && !isOpen { session.stop() }
    updateVisibility()
  }
}

private struct LabContainer: View {
  @EnvironmentObject var hub: Hub
  let screen: LabScreen

  var body: some View {
    Group {
      switch screen {
      case .controls: Laboratory(pad: hub.pad, lab: hub.lab)
      case .gyroscope: SensorScreen(lab: hub.lab, pad: hub.pad)
      case .dsu:
        if hub.active {
          MotionServerScreen(server: hub.motionServer, pad: hub.pad, games: hub.apps.favorites)
        } else {
          VStack {
            Text(localized("Sin mandos"))
            if hub.motionServer.running { Button(localized("Detener")) { hub.motionServer.stop() } }
          }.frame(width: 450, height: 220)
        }
      }
    }.id(hub.pad.id)
      .onReceive(
        NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.willSleepNotification)
      ) { _ in
        hub.lab.shortcuts.reset()
      }
  }
}
