import AppKit
import UserNotifications

final class ConnectionAlerts: NSObject, UNUserNotificationCenterDelegate {
  @MainActor var select: ((String) -> Void)?
  private let center = UNUserNotificationCenter.current()

  override init() {
    super.init()
    center.delegate = self
  }

  @MainActor func charged(_ pad: Pad, value: Int) async {
    let content = UNMutableNotificationContent()
    content.title = pad.title + " · " + String(value) + "%"
    content.body = localized("Has alcanzado el nivel elegido. Puedes desconectar el cable.")
    content.userInfo = ["device": pad.id]
    try? await center.add(
      UNNotificationRequest(identifier: "charge." + pad.id, content: content, trigger: nil))
  }

  @MainActor func connected(_ pad: Pad, draft: Bool) async {
    guard (try? await center.requestAuthorization(options: [.alert])) == true else { return }
    let content = UNMutableNotificationContent()
    content.title = pad.title + localized(" conectado")
    content.body =
      draft
      ? localized("Nuevo borrador. Abre Perfiles para configurarlo.")
      : localized("Tu mando está disponible en Pulso.")
    content.userInfo = ["device": pad.id]
    try? await center.add(
      UNNotificationRequest(identifier: "pad." + pad.id, content: content, trigger: nil))
  }

  func userNotificationCenter(
    _ center: UNUserNotificationCenter, willPresent notification: UNNotification
  ) async -> UNNotificationPresentationOptions {
    [.banner, .list]
  }

  func userNotificationCenter(
    _ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse
  ) async {
    guard let id = response.notification.request.content.userInfo["device"] as? String else {
      return
    }
    await MainActor.run {
      select?(id)
      NSApp.activate(ignoringOtherApps: true)
      NSApp.windows.first { $0.identifier?.rawValue.hasPrefix("library") == true }?
        .makeKeyAndOrderFront(nil)
    }
  }
}
