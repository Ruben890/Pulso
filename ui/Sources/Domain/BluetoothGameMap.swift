import Foundation

enum BluetoothGameMap {
  enum Failure: Error { case conflictingProfiles, invalidButtons }

  static let environmentKey = "SDL_GAMECONTROLLERCONFIG"
  // SDL HIDAPI bindings observed for 045E:0B13 over Bluetooth on macOS.
  private static let guid = "0500c6515e040000130b000009056800"
  private static let outputs = [
    "a", "b", "x", "y", "leftshoulder", "rightshoulder", "leftstick", "rightstick", "start", "back",
  ]
  private static let inputs = [0, 1, 2, 3, 9, 10, 7, 8, 6, 4]
  private static let fixed =
    "guide:b5,misc1:b11,dpup:h0.1,dpright:h0.2,dpdown:h0.4,dpleft:h0.8,lefttrigger:a4,righttrigger:a5,leftx:a0,lefty:a1,rightx:a2,righty:a3,crc:51c6,platform:macOS,"

  static func mapping(for profiles: [Settings]) throws -> String? {
    guard let buttons = profiles.first?.buttons else { return nil }
    guard profiles.allSatisfy({ $0.buttons == buttons }) else { throw Failure.conflictingProfiles }
    let original = Array(outputs.indices)
    guard buttons.sorted() == original else { throw Failure.invalidButtons }
    guard buttons != original else { return nil }
    let bindings = buttons.enumerated().map { source, target in
      outputs[target] + ":b" + String(inputs[source])
    }
    return guid + ",*," + bindings.joined(separator: ",") + "," + fixed
  }
}
