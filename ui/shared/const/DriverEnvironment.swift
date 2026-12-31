struct DriverEnvironment {
  private init() {}

  static let ble = "PULSO_BLE_V1"
  static let imu = "PULSO_IMU_V1"
  static let haptics = "PULSO_HAPTICS_V1"
  static let stick = "PULSO_STICK_V1"
  static let live = "PULSO_LIVE_V1"
  static let share = "PULSO_SHARE"
  static let launchPipe = "PULSO_LAUNCH_PIPE"
  static let usbSession = "PULSO_USB_SESSION"
  static let dynamicAPI = "SDL3_DYNAMIC_API"
  static let fallbackLibraryPath = "DYLD_FALLBACK_LIBRARY_PATH"
  static let joyConCombine = "SDL_JOYSTICK_HIDAPI_COMBINE_JOY_CONS"
  static let joyConDriver = "SDL_JOYSTICK_HIDAPI_JOY_CONS"
}
