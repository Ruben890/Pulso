import Foundation

enum InstanceLock {
  static func acquire() -> Bool {
    let path: URL
    do {
      path = try LauncherFiles.prepareSupportFolder()
    } catch {
      NSLog(AppIdentity.errorFormat, String(describing: error))
      exit(EXIT_FAILURE)
    }
    // Keep the descriptor open until process exit. Helpers must never inherit the lock.
    let fd = open(
      path.appendingPathComponent(AppIdentity.lockFile).path,
      O_CREAT | O_RDWR | O_NOFOLLOW | O_CLOEXEC,
      0o600)
    guard fd >= 0 else { exit(EXIT_FAILURE) }
    if flock(fd, LOCK_EX | LOCK_NB) == 0 { return true }
    let busy = errno == EWOULDBLOCK
    close(fd)
    guard busy else { exit(EXIT_FAILURE) }
    return false
  }
}
