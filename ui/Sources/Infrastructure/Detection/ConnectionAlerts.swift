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
    content.body = localized(CommonMessage.targetChargeReached)
    content.userInfo = [DeviceNotification.device: pad.id]
    try? await center.add(
      UNNotificationRequest(
        identifier: DeviceNotification.charge + pad.id, content: content, trigger: nil))
  }

  @MainActor func connected(_ pad: Pad, draft: Bool) async {
    guard (try? await center.requestAuthorization(options: [.alert])) == true else { return }
    let content = UNMutableNotificationContent()
    content.title = pad.title + localized(CommonMessage.connected)
    content.body =
      draft
      ? localized(CommonMessage.draftCreated)
      : localized(CommonMessage.yourControllerIsAvailableInPulso)
    content.userInfo = [DeviceNotification.device: pad.id]
    try? await center.add(
      UNNotificationRequest(
        identifier: DeviceNotification.pad + pad.id, content: content, trigger: nil))
  }

  func userNotificationCenter(
    _ center: UNUserNotificationCenter, willPresent notification: UNNotification
  ) async -> UNNotificationPresentationOptions {
    [.banner, .list]
  }

  func userNotificationCenter(
    _ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse
  ) async {
    guard
      let id = response.notification.request.content.userInfo[DeviceNotification.device] as? String
    else {
      return
    }
    await MainActor.run {
      select?(id)
      NSApp.activate(ignoringOtherApps: true)
      NSApp.windows.first { $0.identifier?.rawValue.hasPrefix(Screen.library.rawValue) == true }?
        .makeKeyAndOrderFront(nil)
    }
  }
}
