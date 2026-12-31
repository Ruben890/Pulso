struct SystemTool {
  private init() {}

  static let power = "/usr/bin/pmset"
  static let openFiles = "/usr/sbin/lsof"
  static let hapticPrefix = "/tmp/pulso-haptic-"

  static let nameField = "n"

  static func openFileArguments(pid: Int32) -> [String] { ["-p", String(pid), "-Fn"] }

  static func hapticLock(user: UInt32, registry: UInt64) -> String {
    hapticPrefix + String(user) + "-" + String(registry)
  }
}
