import Foundation

extension Pad {
  var transportLinkKey: String { "controller.link." + key }

  var supportsLink: Bool {
    !isBluetooth && nativeHID == 1 && published != 1 && !editable && vid > 0
  }

  func acceptsWirelessKey(_ candidate: String) -> Bool {
    let prefix = wiredSeries ? "1118-2835-bt-" : modelPrefix + "bt-"
    guard supportsLink, candidate.hasPrefix(prefix) else { return false }
    let suffix = candidate.dropFirst(prefix.count)
    return (1...200).contains(suffix.count) && suffix.allSatisfy { $0.isHexDigit || $0 == "-" }
  }

  func linkedKey(in defaults: UserDefaults = .standard) -> String? {
    guard supportsLink, let saved = defaults.string(forKey: transportLinkKey),
      acceptsWirelessKey(saved),
      ControllerMembership.load(from: defaults).wirelessKeys(for: self).contains(saved)
    else { return nil }
    return saved
  }

  var sharedKey: String { linkedKey() ?? registrationKey }
}

struct TransportSelection {
  private var waiting: String?
  private var until = Date.distantPast
  private(set) var resume = false

  mutating func replacement(
    previous: Pad, devices: [Pad], running: Bool, now: Date = Date(),
    defaults: UserDefaults = .standard
  ) -> Pad? {
    if now >= until {
      waiting = nil
      resume = false
    }
    if waiting == nil && !previous.id.isEmpty && !devices.contains(where: { $0.id == previous.id })
    {
      if previous.isBluetooth || previous.linkedKey(in: defaults) != nil {
        waiting = previous.linkedKey(in: defaults) ?? previous.registrationKey
        resume = running
        until = now.addingTimeInterval(30)
      }
    }
    guard now < until, let waiting else { return nil }
    let matches = devices.filter { ($0.linkedKey(in: defaults) ?? $0.registrationKey) == waiting }
    guard matches.count == 1 else { return nil }
    self.waiting = nil
    return matches.first
  }
}
