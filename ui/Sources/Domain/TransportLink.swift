import Foundation

extension Pad {
  var serialLink: String? {
    guard supportsLink, let serial = transportSerial ?? serial, !serial.isEmpty,
      serial.utf8.count <= 100
    else { return nil }
    if wiredSeries && serial.count == 28 && serial.allSatisfy({ $0.isHexDigit }) {
      return "1118-2835-bt-" + serial.lowercased()
    }
    let encoded = serial.utf8.map { String(format: "%02x", $0) }.joined()
    return (wiredSeries ? "1118-2835-" : modelPrefix) + "bt-" + encoded
  }

  var transportLinkKey: String { "controller.link." + (serialLink ?? key) }

  var supportsLink: Bool {
    ambiguousLink != true && !isBluetooth && !isOffline && published != 1 && vid > 0
      && (nativeHID == 1 || editable)
  }

  func acceptsWirelessKey(_ candidate: String) -> Bool {
    let prefix = wiredSeries ? "1118-2835-bt-" : modelPrefix + "bt-"
    guard supportsLink, candidate.hasPrefix(prefix) else { return false }
    let suffix = candidate.dropFirst(prefix.count)
    return (1...200).contains(suffix.count) && suffix.allSatisfy { $0.isHexDigit || $0 == "-" }
  }

  func allowsManualLink(_ candidate: String) -> Bool {
    guard supportsLink else { return false }
    let parts = candidate.split(separator: "-", maxSplits: 3, omittingEmptySubsequences: false)
    guard parts.count == 4, parts[0] == String(vid), let product = UInt16(parts[1]),
      product > 0, parts[2] == "bt", (1...200).contains(parts[3].count)
    else { return false }
    return parts[3].allSatisfy { $0.isHexDigit || $0 == "-" }
  }

  func linkedKey(in defaults: UserDefaults = .standard) -> String? {
    guard supportsLink else { return nil }
    let choices = ControllerMembership.load(from: defaults).wirelessKeys(for: self)
    if let saved = defaults.string(forKey: transportLinkKey) {
      return choices.contains(saved) ? saved : nil
    }
    guard let serialLink, let raw = transportSerial ?? serial,
      Set(raw.trimmingCharacters(in: .whitespacesAndNewlines)).count > 1
    else { return nil }
    if choices.contains(serialLink) && acceptsWirelessKey(serialLink) { return serialLink }
    // Cross-product matches require a unique, complete serial from the same vendor.
    guard raw.utf8.count >= 8 else { return nil }
    let suffix = "-bt-" + String(serialLink.split(separator: "-").last ?? "")
    let matches = choices.filter { $0.hasSuffix(suffix) }
    return matches.count == 1 ? matches.first : nil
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
