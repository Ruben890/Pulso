struct PreferenceKey {
  private init() {}

  static let loginConfigured = "loginItemConfigured"
  static let labResult = "lab.result."
  static let language = "language"
  static let temporary = "usbTemporary"
  static let scan = "scan"
  static let hid = "hid"
  static let automaticMotion = "dsu.auto"
  static let motionPort = "dsu.port"
  static let motionRate = "dsu.rate"
  static let favorites = "launcher.favorites"
  static let themes = "themes.imported"
  static let savedControllers = "savedControllers.v1"
  static let aliasPrefix = "controllerName."

  static let disabledSlots = "dsu.unassigned"

  static func pairing(_ registration: String) -> String { "controller.paired." + registration }

  static func slot(_ index: Int) -> String { "dsu.slot.\(index)" }
  static let shortcuts = "shortcuts.v1."
  static let backgroundShortcuts = "shortcuts.background."
  static let chargeReminder = "chargeReminder."
  static let stickMotion = "stickMotion."
  static let nintendoMotion = "imu.v1."
  static let gyroBias = "gyro.bias."
  static let motionRoute = "motion.dsu.v1."
  static let controllerArtwork = "art.controller."
  static let recoveredArtwork = "art.recoveredUnassigned.v1"
  static let historyVersion = "v2."
  static let joyConPair = "joycon.pair.v1"

  static let shortcutAppSuffix = ".app"
}
