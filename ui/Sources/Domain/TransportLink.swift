import Foundation

extension Pad {
  var serialLink: String? {
    guard supportsLink, let serial = transportSerial, !serial.isEmpty, serial.utf8.count <= 100
    else { return nil }
    if wiredSeries && serial.count == 28 && serial.allSatisfy({ $0.isHexDigit }) {
      return "1118-2835-bt-" + serial.lowercased()
    }
    let encoded = serial.utf8.map { String(format: "%02x", $0) }.joined()
    return (wiredSeries ? "1118-2835-" : modelPrefix) + "bt-" + encoded
  }

  var transportLinkKey: String { "controller.link." + (serialLink ?? key) }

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
    guard supportsLink else { return nil }
    let override = defaults.string(forKey: transportLinkKey)
    if override == "" { return nil }
    guard let saved = override ?? serialLink,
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
