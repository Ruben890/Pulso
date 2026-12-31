import Foundation

extension ChargeReminder {
  static func key(_ device: Pad, profile: String?) -> String {
    PreferenceKey.chargeReminder + device.sharedKey + "."
      + Data((profile ?? "").utf8).base64EncodedString()
  }
}
