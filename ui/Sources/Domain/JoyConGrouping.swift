import Foundation

enum JoyConGrouping {
  static let preference = "joycon.pair.v1"
  static let combine = "SDL_JOYSTICK_HIDAPI_COMBINE_JOY_CONS"
  static let driver = "SDL_JOYSTICK_HIDAPI_JOY_CONS"

  static func available(_ pads: [Pad]) -> Bool {
    let devices = pads.filter { NintendoDevice($0)?.joyCon == true }
    guard devices.count == 2, devices[0].id != devices[1].id else { return false }
    let models = Set(devices.compactMap { NintendoDevice($0) })
    return models == [.left, .right] || models == [.left2, .right2]
  }

  static func options(_ pads: [Pad], paired: Bool) -> [String: String] {
    guard available(pads) else { return [:] }
    return [driver: "1", combine: paired ? "1" : "0"]
  }
}
