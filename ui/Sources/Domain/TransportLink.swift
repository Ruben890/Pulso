import Foundation

extension Pad {
  var serialLink: String? {
    guard supportsLink, let serial = transportSerial ?? serial, !serial.isEmpty,
      serial.utf8.count <= ProfilePath.serialByteLimit
    else { return nil }
    if wiredSeries && serial.count == 28 && serial.allSatisfy({ $0.isHexDigit }) {
      return ProfilePath.seriesWireless + serial.lowercased()
    }
    let encoded = serial.utf8.map { String(format: ProfilePath.hexFormat, $0) }.joined()
    return (wiredSeries ? ProfilePath.seriesModel : modelPrefix) + ProfilePath.wirelessPrefix
      + encoded
  }

  var transportLinkKey: String { ProfilePath.transportLink + (serialLink ?? key) }

  var supportsLink: Bool {
    ambiguousLink != true && !isBluetooth && !isOffline && published != 1 && vid > 0
      && (nativeHID == 1 || editable)
  }

  func acceptsWirelessKey(_ candidate: String) -> Bool {
    let prefix = wiredSeries ? ProfilePath.seriesWireless : modelPrefix + ProfilePath.wirelessPrefix
    guard supportsLink, candidate.hasPrefix(prefix) else { return false }
    let suffix = candidate.dropFirst(prefix.count)
    return ProfilePath.encodedLength.contains(suffix.count)
      && suffix.allSatisfy { $0.isHexDigit || $0 == ProfilePath.separator }
  }

  func allowsManualLink(_ candidate: String) -> Bool {
    guard supportsLink else { return false }
    let parts = candidate.split(
      separator: ProfilePath.separator, maxSplits: 3, omittingEmptySubsequences: false)
    guard parts.count == 4, parts[0] == String(vid), let product = UInt16(parts[1]),
      product > 0, parts[2] == ProfilePath.bluetooth,
      ProfilePath.encodedLength.contains(parts[3].count)
    else { return false }
    return parts[3].allSatisfy { $0.isHexDigit || $0 == ProfilePath.separator }
  }
}
