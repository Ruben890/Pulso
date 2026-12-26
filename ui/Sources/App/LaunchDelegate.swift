import SwiftUI

@MainActor final class LaunchDelegate: NSObject, NSApplicationDelegate {
  private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
  private let panel = NSPopover()
  private var show: OpenWindowAction?
  private let hub: Hub

  override init() {
    SingleInstance.acquire()
    hub = Hub()
    super.init()
  }

  @objc private func requestLibrary(_ notification: Notification) {
    DispatchQueue.main.async { self.present(.library) }
  }

  func connect(_ action: OpenWindowAction) -> Hub {
    show = action
    return hub
  }

  func applicationDidFinishLaunching(_ notification: Notification) {
    DistributedNotificationCenter.default().addObserver(
      self, selector: #selector(requestLibrary(_:)), name: SingleInstance.reopen, object: nil)
    let event = NSAppleEventManager.shared().currentAppleEvent
    if let button = statusItem.button {
      button.image = NSImage(
        systemSymbolName: "gamecontroller.fill", accessibilityDescription: "Pulso")
      button.toolTip = "Pulso"
      button.target = self
      button.action = #selector(clicked(_:))
      button.sendAction(on: [.leftMouseUp, .rightMouseUp])
    }
    panel.behavior = .transient
    // SwiftUI handles reopen events before forwarding them to the adapted delegate.
    DispatchQueue.main.async {
      NSAppleEventManager.shared().setEventHandler(
        self, andSelector: #selector(self.reopen(_:reply:)),
        forEventClass: AEEventClass(kCoreEventClass), andEventID: AEEventID(kAEReopenApplication))
    }
    guard !CommandLine.arguments.contains("--background"),
      !CommandLine.arguments.contains("--sample"),
      event?.paramDescriptor(forKeyword: AEKeyword(keyAELaunchedAsLogInItem)) == nil,
      event?.paramDescriptor(forKeyword: AEKeyword(keyAELaunchedAsServiceItem)) == nil,
      event?.paramDescriptor(forKeyword: AEKeyword(keyAEPropData))?.enumCodeValue
        != OSType(keyAELaunchedAsLogInItem)
    else { return }
    DispatchQueue.main.async { self.present(.library) }
  }

  @objc private func reopen(_ event: NSAppleEventDescriptor, reply: NSAppleEventDescriptor) {
    present(.library)
  }

  @objc private func clicked(_ button: NSStatusBarButton) {
    if NSApp.currentEvent?.type == .leftMouseUp
      && NSApp.currentEvent?.modifierFlags.contains(.control) != true
    {
      if panel.isShown {
        panel.performClose(nil)
        return
      }
      panel.contentViewController = NSHostingController(
        rootView: Panel(open: { [weak self] screen in self?.present(screen) }).environmentObject(
          hub))
      panel.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
    } else {
      present(.library)
    }
  }

  private func present(_ screen: Screen) {
    panel.performClose(nil)
    NSApp.activate(ignoringOtherApps: true)
    show?(id: screen.rawValue)
  }

  func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool
  {
    present(.library)
    return false
  }

  func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    false
  }
}
