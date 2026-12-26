import SwiftUI

@MainActor final class LabWindow: NSObject, NSWindowDelegate {
  let session = LabSession()
  private var window: NSWindow?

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

  func windowWillClose(_ notification: Notification) {
    session.stop()
    window = nil
  }
}

private struct LabContainer: View {
  @EnvironmentObject var hub: Hub

  var body: some View {
    Laboratory(pad: hub.pad, lab: hub.lab).id(hub.pad.id)
  }
}
