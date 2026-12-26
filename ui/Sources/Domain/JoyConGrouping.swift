import Foundation

enum JoyConGrouping {
  static let preference = "joycon.pair.v1"
  static let combine = "SDL_JOYSTICK_HIDAPI_COMBINE_JOY_CONS"
  static let driver = "SDL_JOYSTICK_HIDAPI_JOY_CONS"

  static func available(_ pads: [Pad]) -> Bool {
    let devices = pads.filter {
      $0.vid == 0x057e && $0.nativeHID == 1 && !$0.isOffline && $0.published != 1
    }
    let left = devices.filter { $0.pid == 0x2006 }
    let right = devices.filter { $0.pid == 0x2007 }
    return left.count == 1 && right.count == 1 && left.first?.id != right.first?.id
  }

  static func options(_ pads: [Pad], paired: Bool) -> [String: String] {
    guard available(pads) else { return [:] }
    return [driver: "1", combine: paired ? "1" : "0"]
  }
}
