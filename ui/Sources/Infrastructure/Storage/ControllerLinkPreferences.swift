import Foundation

private struct ControllerLinkPreferences: ControllerLinks {
  let defaults: UserDefaults

  func remember(_ peer: String, for registration: String) {
    if self.peer(for: registration) != peer {
      defaults.set(peer, forKey: PreferenceKey.pairing(registration))
    }
  }

  func peer(for registration: String) -> String? {
    defaults.string(forKey: PreferenceKey.pairing(registration))
  }

  func linkedKey(for pad: Pad) -> String? {
    pad.linkedKey(in: defaults)
  }
}

extension ControllerInventory {
  init(scanned: [Pad] = [], paired: [Pad] = [], defaults: UserDefaults = .standard) {
    self.init(
      scanned: scanned, paired: paired, store: ControllerLinkPreferences(defaults: defaults))
  }
}

extension TransportSelection {
  mutating func replacement(
    previous: Pad, devices: [Pad], running: Bool, now: Date = Date(),
    defaults: UserDefaults = .standard
  ) -> Pad? {
    replacement(
      previous: previous, devices: devices, running: running, now: now,
      store: ControllerLinkPreferences(defaults: defaults))
  }
}
