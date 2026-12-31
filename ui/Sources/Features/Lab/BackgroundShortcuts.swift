import AppKit
import Combine

@MainActor final class BackgroundShortcuts {
  private var sessions = [String: LabSession]()
  private var observations = Set<AnyCancellable>()
  private var sleeping = false
  private weak var hub: Hub?

  private var front: String? { NSWorkspace.shared.frontmostApplication?.bundleURL?.path }

  func attach(_ hub: Hub) {
    self.hub = hub
    NotificationCenter.default.publisher(for: NSApplication.willTerminateNotification).sink {
      [weak hub] _ in
      hub?.motionServer.stop()
    }.store(in: &observations)
    let center = NSWorkspace.shared.notificationCenter
    for event in [
      NSWorkspace.didActivateApplicationNotification, NSWorkspace.willSleepNotification,
      NSWorkspace.didWakeNotification, NSWorkspace.sessionDidResignActiveNotification,
      NSWorkspace.sessionDidBecomeActiveNotification,
    ] {
      center.publisher(for: event).receive(on: DispatchQueue.main).sink { [weak self] _ in
        guard let self else { return }
        if event == NSWorkspace.willSleepNotification
          || event == NSWorkspace.sessionDidResignActiveNotification
        {
          self.sleeping = true
        } else if event != NSWorkspace.didActivateApplicationNotification {
          self.sleeping = false
        }
        self.sync(reset: true)
      }.store(in: &observations)
    }
    hub.lab.beforeStart = { [weak self] pad in self?.remove(pad.id) }
    hub.lab.afterStop = { [weak self] in
      Task { @MainActor in self?.sync() }
    }
  }

  private func remove(_ id: String) {
    sessions.removeValue(forKey: id)?.stop()
  }

  private func permitted(_ device: Pad, hub: Hub) -> Bool {
    hub.enabled && !sleeping
      && ShortcutScope.load(device).permits(front: front, favorites: hub.apps.favorites)
  }

  func sync(reset: Bool = false) {
    guard let hub else { return }
    let devices = hub.pads
    let selected = hub.pad
    hub.motionServer.sync(devices, game: front ?? "", enabled: hub.enabled && !sleeping)
    func needed(_ pad: Pad) -> Bool {
      hub.motionServer.slot(pad) != nil || permitted(pad, hub: hub)
    }
    let allow = permitted(selected, hub: hub)
    if reset || hub.lab.allowBackground != allow { hub.lab.shortcuts.reset() }
    hub.lab.allowBackground = allow
    hub.lab.suspended = sleeping
    for id in Array(sessions.keys) {
      guard let device = devices.first(where: { $0.id == id }), needed(device),
        sessions[id]?.matches(device) == true, !hub.lab.matches(device)
      else {
        remove(id)
        continue
      }
      if reset { sessions[id]?.shortcuts.reset() }
    }
    for device in devices where !hub.lab.matches(device) && needed(device) {
      guard sessions.count < 16 || sessions[device.id] != nil else { break }
      let streaming = hub.motionServer.slot(device) != nil
      let profile: String?
      if device.id == selected.id {
        profile = hub.profiles.activeName
      } else {
        profile = try? ProfileDocument.read(device).book.activeName
      }
      let rules = ShortcutStore(pad: device, profile: profile).load().filter {
        $0.action != .recenter
      }
      guard streaming || !rules.isEmpty else {
        remove(device.id)
        continue
      }
      if let session = sessions[device.id] {
        if reset { session.shortcuts.configure(rules) }
        continue
      }
      let session = LabSession()
      session.motionServer = hub.motionServer
      session.backgroundOnly = true
      session.inventory = hub.lab.inventory
      session.prepare = hub.lab.prepare
      session.shortcuts.configure(rules)
      session.shortcuts.perform = { [weak self, weak session] action in
        guard let self, let session, self.sessions[device.id] === session, session.active,
          let hub = self.hub, !hub.saving, self.permitted(device, hub: hub),
          hub.pads.contains(where: { session.matches($0) })
        else { return }
        if hub.pad.id == device.id {
          hub.performShortcut(action)
        } else {
          self.apply(action, to: device, hub: hub)
        }
      }
      sessions[device.id] = session
      session.start(device)
    }
  }

  private func apply(_ action: ShortcutAction, to device: Pad, hub: Hub) {
    do {
      if action == .gesture {
        hub.motionServer.gesture(device)
        return
      }
      if action == .toggleMotion {
        hub.apps.toggleMotion(device)
        return
      }
      var doc = try ProfileDocument.read(device)
      if action == .vibration {
        doc.settings.vibrationEnabled = doc.settings.vibrationEnabled == false
      } else {
        guard let name = doc.book.adjacent(action), let settings = doc.book.entries[name] else {
          return
        }
        doc.book.activeName = name
        doc.settings = settings
      }
      try doc.settings.write(device, profiles: doc.book)
      if action != .vibration { sync(reset: true) }
    } catch { hub.error = localized(CommonMessage.couldNotSaveProfile) }
  }
}
