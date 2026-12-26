import SwiftUI

@MainActor final class LabWindow: NSObject, NSWindowDelegate {
  let session = LabSession()
  private var window: NSWindow?
  var isOpen: Bool { window != nil }

  func show(_ hub: Hub) {
    if window == nil {
      let view = LabContainer().environmentObject(hub)
      let panel = NSWindow(contentViewController: NSHostingController(rootView: view))
      panel.isReleasedWhenClosed = false
      panel.title = localized("Pulso · Laboratorio")
      panel.delegate = self
      panel.center()
      window = panel
    }
    NSApp.activate(ignoringOtherApps: true)
    window?.makeKeyAndOrderFront(nil)
  }

  func windowDidChangeOcclusionState(_ notification: Notification) {
    guard let panel = notification.object as? NSWindow, panel === window else { return }
    session.setVisible(panel.occlusionState.contains(.visible) || panel.attachedSheet != nil)
  }

  func windowWillClose(_ notification: Notification) {
    session.stop()
    session.setVisible(true)
    window = nil
  }
}

private struct LabContainer: View {
  @EnvironmentObject var hub: Hub

  var body: some View {
    Laboratory(pad: hub.pad, lab: hub.lab).id(hub.pad.id)
      .onReceive(
        NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.willSleepNotification)
      ) { _ in
        hub.lab.shortcuts.reset()
      }
  }
}
