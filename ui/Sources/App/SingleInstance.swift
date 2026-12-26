import AppKit

enum SingleInstance {
  static let reopen = Notification.Name("local.udc.pulso.showLibrary")

  static func acquire() {
    let path = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(
      "Library/Application Support/UDC")
    do {
      try FileManager.default.createDirectory(at: path, withIntermediateDirectories: true)
    } catch {
      NSLog("Pulso: %@", error.localizedDescription)
      exit(EXIT_FAILURE)
    }
    // Keep the descriptor open until process exit. Helpers must never inherit the lock.
    let fd = open(
      path.appendingPathComponent("pulso.lock").path, O_CREAT | O_RDWR | O_NOFOLLOW | O_CLOEXEC,
      0o600)
    guard fd >= 0 else { exit(EXIT_FAILURE) }
    if flock(fd, LOCK_EX | LOCK_NB) == 0 { return }
    let busy = errno == EWOULDBLOCK
    close(fd)
    guard busy else { exit(EXIT_FAILURE) }
    if !CommandLine.arguments.contains("--background") {
      DistributedNotificationCenter.default().postNotificationName(
        reopen, object: nil, userInfo: nil, deliverImmediately: true)
    }
    exit(EXIT_SUCCESS)
  }
}
