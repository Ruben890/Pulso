struct BundlePath {
  private init() {}

  static let applications = "/Applications"
  static let binaries = "Contents/MacOS"
  static let helper = "Contents/Helpers/ControllerAdapter.app/Contents/MacOS/controller-adapter"
  static let usbFolder = "usb-adapter/lib"
  static let usbLibrary = "libusb-1.0.dylib"
  static let sdlAdapter = "PulsoSDL3.dylib"
  static let sdlLibraries = ["libSDL3.dylib", "libSDL3.0.dylib", "SDL3.framework/SDL3"]
  static let sdlEntry = "_SDL_DYNAPI_entry"
  static let searchPathSeparator: Character = ":"

  static let sdlInstallNames = ["SDL3", "libSDL3.0.dylib", "libSDL3.dylib"]
  static let sdlSymbolPrefix = "_SDL_"
}
