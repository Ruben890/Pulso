import Foundation

extension Pad {
  var profile: DeviceProfile? { ProfileCatalog.bundled.first { $0.vid == vid && $0.pid == pid } }
  var title: String {
    if let alias = UserDefaults.standard.string(forKey: aliasKey) { return alias }
    return detectedTitle
  }

  var aliasKey: String { PreferenceKey.aliasPrefix + sharedKey }

  var detectedTitle: String {
    if wiredSeries { return Glyph.series.label }
    let text = product.trimmingCharacters(in: .whitespacesAndNewlines)
    if !text.isEmpty { return text }
    return profile?.appearance?.name ?? brand
      ?? localized(
        isBluetooth
          ? CommonMessage.bluetoothController.rawValue : CommonMessage.usbController.rawValue)
  }
}
