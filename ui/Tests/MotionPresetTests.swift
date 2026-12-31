import Foundation

func motionPresetTests() throws {
  let gestures: [MotionGesture] = [
    .none, .shake, .forward, .back, .left, .right, .turn, .pitch, .roll, .up, .down, .circle,
    .oscillate, .throwing, .alternate, .center,
  ]
  precondition(GestureLabel.options.map(\.gesture) == gestures)
  precondition(Set(gestures) == Set(MotionGesture.allCases))
  precondition(gestures.map(\.rawValue) == Array(UInt8(0)...15))
  let modes: [MotionMode] = [.stick, .physical, .hybrid, .automatic]
  let planes: [RotationPlane] = [.pitchYaw, .pitchRoll, .yawRoll]
  let axes: [TiltAxis] = [.automatic, .pitch, .yaw, .roll, .pitchRoll]
  precondition(modes.map(\.rawValue) == [0, 1, 2, 3])
  precondition(planes.map(\.rawValue) == [0, 1, 2])
  precondition(axes.map(\.rawValue) == [0, 1, 2, 3, 4])
  let presets = MotionPreset.allCases
  precondition(presets.map(\.id) == [.aim, .joy, .shake, .party, .sports, .tilt, .spin, .stick])
  precondition(presets.allSatisfy { $0.settings.valid })
  let expected = ["Genérico", "Joy-Con L", "Joy-Con R", "Joy-Con L + R", "Switch Pro"]
  let names = try LogicalController.allCases.map { controller in
    let data = try JSONEncoder().encode(controller)
    let decoded = try JSONDecoder().decode(LogicalController.self, from: data)
    precondition(decoded == controller)
    return try JSONDecoder().decode(String.self, from: data)
  }
  precondition(names == expected)
  precondition(
    (try? JSONDecoder().decode(LogicalController.self, from: Data(#""unknown""#.utf8))) == nil)
  for language in ["es", "en"] {
    AppLanguage.$overrideCatalog.withValue(resourceBundle(language)) {
      var labels = presets.map(\.title) + LogicalController.allCases.map(\.title)
      labels += GestureLabel.options.map { localized($0.key) }
      labels += TiltResponse.allCases.map(\.title)
      labels += TiltOrientation.allCases.map(\.title)
      labels += TriggerPreset.allCases.map(\.title)
      labels += MotionStyle.allCases.map(\.title)
      precondition(labels.allSatisfy { !$0.isEmpty && !$0.hasPrefix("ui.") })
    }
  }
}
