import AppKit

enum SingleInstance {
  static func acquire() {
    guard !InstanceLock.acquire() else { return }
    if !LaunchOptions.current.background {
      DistributedNotificationCenter.default().postNotificationName(
        AppIdentity.reopen, object: nil, userInfo: nil, deliverImmediately: true)
    }
    exit(EXIT_SUCCESS)
  }
}
