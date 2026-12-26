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
    let allow = permitted(selected, hub: hub)
    if reset || hub.lab.allowBackground != allow { hub.lab.shortcuts.reset() }
    hub.lab.allowBackground = allow
    hub.lab.suspended = sleeping
    for id in Array(sessions.keys) {
      guard let device = devices.first(where: { $0.id == id }), permitted(device, hub: hub),
        sessions[id]?.matches(device) == true, !hub.lab.matches(device)
      else {
        remove(id)
        continue
      }
      if reset { sessions[id]?.shortcuts.reset() }
    }
    for device in devices where !hub.lab.matches(device) && permitted(device, hub: hub) {
      guard sessions.count < 16 || sessions[device.id] != nil else { break }
      let profile: String?
      if device.id == selected.id {
        profile = hub.profiles.activeName
      } else {
        guard let doc = try? ProfileDocument.read(device) else {
          remove(device.id)
          continue
        }
        profile = doc.book.activeName
      }
      let rules = ShortcutStore(pad: device, profile: profile).load().filter {
        $0.action != .recenter
      }
      guard !rules.isEmpty else {
        remove(device.id)
        continue
      }
      if let session = sessions[device.id] {
        if reset { session.shortcuts.configure(rules) }
        continue
      }
      let session = LabSession()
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
    } catch { hub.error = localized("No se pudo guardar el perfil.") }
  }
}
