import Foundation

enum ChargeReminder: Int, CaseIterable {
  case disabled = 0
  case preserve = 80
  case full = 100

  static func key(_ device: Pad, profile: String?) -> String {
    "chargeReminder." + device.sharedKey + "." + Data((profile ?? "").utf8).base64EncodedString()
  }

  func reached(_ percent: Int?) -> Bool {
    guard self != .disabled, let percent else { return false }
    return (rawValue...100).contains(percent)
  }
}
