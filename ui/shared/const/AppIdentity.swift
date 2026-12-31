import Foundation

struct AppIdentity {
  private init() {}

  private static let versionKey = "CFBundleShortVersionString"
  private static let buildKey = "CFBundleVersion"
  static let entitlementDocumentation = URL(
    string:
      "https://developer.apple.com/documentation/bundleresources/entitlements/com.apple.developer.hid.virtual.device"
  )!
  static var versionDescription: String {
    let info = Bundle.main.infoDictionary
    let version = info?[versionKey] as? String ?? "—"
    let build = info?[buildKey] as? String ?? "—"
    return "\(version) (\(build))"
  }

  static let name = "Pulso"
  static let reopen = Notification.Name("local.udc.pulso.showLibrary")
  static let lockFile = "pulso.lock"
  static let errorFormat = "Pulso: %@"

  static let sampleID = "sample"
}
