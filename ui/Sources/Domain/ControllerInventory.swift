import Foundation

struct ControllerInventory: Equatable {
  var connected = [Pad]()
  var offline = [Pad]()

  static func pairingKey(_ registration: String) -> String { "controller.paired." + registration }

  init(scanned: [Pad] = [], paired: [Pad] = [], defaults: UserDefaults = .standard) {
    let live = scanned.filter { !$0.isOffline }
    let bluetooth = live.filter(\.isBluetooth)
    let online = paired.filter { !$0.isOffline }
    for pad in bluetooth {
      let candidates = online.filter { $0.vid == pad.vid && $0.pid == pad.pid }
      guard candidates.count == 1, let peer = candidates.first,
        bluetooth.filter({ $0.vid == pad.vid && $0.pid == pad.pid }).count == 1,
        peer.id.hasPrefix("paired-"), !(pad.serial ?? "").isEmpty
      else { continue }
      let key = Self.pairingKey(pad.registrationKey)
      if defaults.string(forKey: key) != peer.id { defaults.set(peer.id, forKey: key) }
    }

    let owners = Dictionary(grouping: live.filter(\.supportsLink)) {
      $0.linkedKey(in: defaults) ?? $0.transportLinkKey
    }
    let conflicts = Set(
      owners.values.filter { Set($0.map(\.id)).count > 1 }.flatMap { $0.map(\.id) })
    let links = Set(
      live.filter { !conflicts.contains($0.id) }.compactMap { $0.linkedKey(in: defaults) })
    var seen = Set<String>()
    for var pad in live {
      if conflicts.contains(pad.id) { pad.ambiguousLink = true }
      if pad.isBluetooth && links.contains(pad.registrationKey) { continue }
      let identity = pad.linkedKey(in: defaults) ?? pad.registrationKey
      guard seen.insert(identity).inserted else { continue }
      connected.append(pad)
    }
    let active = Set(seen.compactMap { defaults.string(forKey: Self.pairingKey($0)) })
    var displayed = Set<String>()
    offline = paired.filter {
      $0.isOffline && !active.contains($0.id) && displayed.insert($0.id).inserted
    }
  }
}
