import Foundation

extension Pad {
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
    let suffix =
      ProfilePath.wirelessSeparator
      + String(serialLink.split(separator: ProfilePath.separator).last ?? "")
    let matches = choices.filter { $0.hasSuffix(suffix) }
    return matches.count == 1 ? matches.first : nil
  }

  var sharedKey: String { linkedKey() ?? registrationKey }
}
